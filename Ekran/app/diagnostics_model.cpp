#include "diagnostics_model.h"

#include "hwio.h"
#include "led_controller.h"
#include "switch_monitor.h"
#include "buzzer_controller.h"
#include "backlight_controller.h"
#include "matrix_keys_monitor.h"
#include "plc_link.h"

#include <QTimer>
#include <QSettings>

namespace smbq6r {

namespace {
const QString kPendantJog = QStringLiteral(
    "ns=4;s=|var|MAT LC-C07.Application.GVL_Teach_Pendant.PendantJog");
const QString kPendantDeadmanS1 = QStringLiteral(
    "ns=4;s=|var|MAT LC-C07.Application.GVL_Teach_Pendant.PendantDeadmanS1");
const QString kPendantDeadmanS2 = QStringLiteral(
    "ns=4;s=|var|MAT LC-C07.Application.GVL_Teach_Pendant.PendantDeadmanS2");
const QString kPendantMode = QStringLiteral(
    "ns=4;s=|var|MAT LC-C07.Application.GVL_Teach_Pendant.PendantMode");
const QString kPendantHeartbeat = QStringLiteral(
    "ns=4;s=|var|MAT LC-C07.Application.GVL_Teach_Pendant.PendantHeartbeat");
const QString kServoEnable = QStringLiteral(
    "ns=4;s=|var|MAT LC-C07.Application.PLC_PRG.pw.Status");
}

DiagnosticsModel::DiagnosticsModel(QObject* parent)
    : QObject(parent)
{
    QSettings settings;
    const QString savedLanguage =
        settings.value(QStringLiteral("ui/language"), QStringLiteral("tr")).toString();
    uiLanguage_ = savedLanguage == QStringLiteral("en")
        ? QStringLiteral("en") : QStringLiteral("tr");
    // Fan signals out of the C++ subsystems into our own NOTIFY signals so
    // every QML binding listens to a single object.
    auto& io = HwIo::instance();
    connect(&io.switches(),   &SwitchMonitor::modeChanged,
            this, &DiagnosticsModel::switchChanged);
    connect(&io.switches(), &SwitchMonitor::modeChanged,
            this, &DiagnosticsModel::updatePhysicalStatusLeds);
    connect(&io.switches(),   &SwitchMonitor::enableChanged,
            this, &DiagnosticsModel::switchChanged);
    connect(&io.matrixKeys(), &MatrixKeysMonitor::keyEvent,
            this, &DiagnosticsModel::keyEvent);

    // Mirror the physical pendant inputs into the PLC's GVL. These are
    // standard-control signals; the hard-wired safety circuit remains the
    // authority for deadman and emergency-stop functions.
    connect(&io.matrixKeys(), &MatrixKeysMonitor::keyEvent, this, [this, &io]() {
        const int code = io.matrixKeys().lastCode();
        const bool pressed = io.matrixKeys().lastPressed();
        const QVariantList map = defaultKeyMap();
        for (int i = 0; i < map.size(); ++i) {
            if (map.at(i).toInt() == code) {
                io.plc().writeBooleanArrayElement(kPendantJog, i, pressed);
                break;
            }
        }
    });
    connect(&io.switches(), &SwitchMonitor::enableChanged, this, [&io]() {
        io.plc().writeNode(kPendantDeadmanS1, io.switches().enableS1());
        io.plc().writeNode(kPendantDeadmanS2, io.switches().enableS2());
    });
    connect(&io.switches(), &SwitchMonitor::modeChanged, this, [&io]() {
        int mode = 0; // STOP / unknown
        if (io.switches().mode() == SwitchMonitor::Mode::Manual) mode = 1;
        else if (io.switches().mode() == SwitchMonitor::Mode::Auto) mode = 2;
        io.plc().writeNode(kPendantMode, mode);
    });

    // PlcLink lives on its own QThread; signals cross thread boundaries
    // automatically because Qt's auto-connection is queued for that case.
    connect(&io.plc(), &PlcLink::stateChanged,
            this, [this](PlcLink::State) {
                emit plcStateChanged();
                updatePhysicalStatusLeds();
            });
    connect(&io.plc(), &PlcLink::valueRead,
            this, &DiagnosticsModel::plcValueRead);
    // Cache subscribed values in plcValues_ as they arrive, then emit
    // plcValuesChanged so QML rebinds. The original plcValueChanged
    // signal is also forwarded for fine-grained listeners.
    connect(&io.plc(), &PlcLink::valueChanged, this,
            [this](const QString& nodeId, const QVariant& v) {
                plcValues_.insert(nodeId, v);
                emit plcValueChanged(nodeId, v);
                emit plcValuesChanged();
                if (nodeId == kServoEnable)
                    updatePhysicalStatusLeds();
            });
    connect(&io.plc(), &PlcLink::readFailed,
            this, &DiagnosticsModel::plcReadFailed);
    connect(&io.plc(), &PlcLink::nodeDiscovered,
            this, &DiagnosticsModel::plcNodeDiscovered);
    connect(&io.plc(), &PlcLink::writeSucceeded,
            this, &DiagnosticsModel::plcWriteSucceeded);
    connect(&io.plc(), &PlcLink::writeFailed,
            this, &DiagnosticsModel::plcWriteFailed);

    connect(&io.plc(), &PlcLink::connected, this, [this, &io]() {
        // Reconnect always starts from a safe all-released JOG state.
        for (int i = 0; i < 14; ++i)
            io.plc().writeBooleanArrayElement(kPendantJog, i, false);
        io.plc().writeNode(kPendantDeadmanS1, io.switches().enableS1());
        io.plc().writeNode(kPendantDeadmanS2, io.switches().enableS2());
        int mode = 0;
        if (io.switches().mode() == SwitchMonitor::Mode::Manual) mode = 1;
        else if (io.switches().mode() == SwitchMonitor::Mode::Auto) mode = 2;
        io.plc().writeNode(kPendantMode, mode);
    });

    pendantHeartbeatTimer_ = new QTimer(this);
    pendantHeartbeatTimer_->setInterval(100);
    connect(pendantHeartbeatTimer_, &QTimer::timeout, this, [this, &io]() {
        if (io.plc().state() == PlcLink::State::Connected)
            io.plc().writeNode(kPendantHeartbeat, ++pendantHeartbeat_);
    });
    pendantHeartbeatTimer_->start();

    QTimer::singleShot(0, this, &DiagnosticsModel::updatePhysicalStatusLeds);

    // Clear the cached snapshot whenever the link goes down so QML
    // doesn't display stale data while the user is reconnecting.
    connect(&io.plc(), &PlcLink::disconnected, this, [this]() {
        plcValues_.clear();
        emit plcValuesChanged();
    });
}

void DiagnosticsModel::setUiLanguage(const QString& language)
{
    const QString normalized = language.toLower() == QStringLiteral("en")
        ? QStringLiteral("en") : QStringLiteral("tr");
    if (uiLanguage_ == normalized) return;
    uiLanguage_ = normalized;
    QSettings().setValue(QStringLiteral("ui/language"), uiLanguage_);
    emit uiLanguageChanged();
}

void DiagnosticsModel::updatePhysicalStatusLeds()
{
    auto& io = HwIo::instance();
    const bool stopOn = io.switches().mode() == SwitchMonitor::Mode::Stop
                     || io.switches().mode() == SwitchMonitor::Mode::None;
    const bool servoOn = io.plc().state() == PlcLink::State::Connected
                      && plcValues_.value(kServoEnable).toBool();

    // Confirmed HN00-09Q6 mapping: 0=ENABLE, 1=SERVO, 2=STOP.
    io.leds().set(0, servoOn);
    io.leds().set(1, servoOn);
    io.leds().set(2, stopOn);
    emit ledChanged();
}

int DiagnosticsModel::ledMask()  const { return HwIo::instance().leds().activeMask(); }
bool DiagnosticsModel::ledReady() const { return HwIo::instance().leds().isReady(); }

QString DiagnosticsModel::mode() const
{
    switch (HwIo::instance().switches().mode()) {
        case SwitchMonitor::Mode::Auto:   return QStringLiteral("Auto");
        case SwitchMonitor::Mode::Manual: return QStringLiteral("Manual");
        case SwitchMonitor::Mode::Stop:   return QStringLiteral("Stop");
        default:                          return QStringLiteral("—");
    }
}
QString DiagnosticsModel::modeByte() const  { return HwIo::instance().switches().modeByte(); }
bool DiagnosticsModel::enableS1() const     { return HwIo::instance().switches().enableS1(); }
bool DiagnosticsModel::enableS2() const     { return HwIo::instance().switches().enableS2(); }
QString DiagnosticsModel::enableByte() const{ return HwIo::instance().switches().enableByte(); }
bool DiagnosticsModel::switchReady() const  { return HwIo::instance().switches().isReady(); }

bool DiagnosticsModel::buzzerReady() const  { return HwIo::instance().buzzer().isReady(); }

int  DiagnosticsModel::backlight() const    { return HwIo::instance().backlight().value(); }
int  DiagnosticsModel::backlightMax() const { return HwIo::instance().backlight().maxValue(); }
bool DiagnosticsModel::backlightReady() const { return HwIo::instance().backlight().isReady(); }

int DiagnosticsModel::lastKeyCode() const   { return HwIo::instance().matrixKeys().lastCode(); }
QString DiagnosticsModel::lastKeyName() const { return HwIo::instance().matrixKeys().lastName(); }
bool DiagnosticsModel::lastKeyPressed() const { return HwIo::instance().matrixKeys().lastPressed(); }
QStringList DiagnosticsModel::keyHistory() const { return HwIo::instance().matrixKeys().history(); }
bool DiagnosticsModel::keysReady() const    { return HwIo::instance().matrixKeys().isReady(); }

bool DiagnosticsModel::simulatorMode()
{
    auto& io = HwIo::instance();
    return io.leds().isSimulator()
        || io.switches().isSimulator()
        || io.buzzer().isSimulator()
        || io.backlight().isSimulator()
        || io.matrixKeys().isSimulator();
}

void DiagnosticsModel::setLed(int port, bool on)
{
    if (HwIo::instance().leds().set(port, on)) emit ledChanged();
}

void DiagnosticsModel::allLedsOff()
{
    HwIo::instance().leds().allOff();
    emit ledChanged();
}

void DiagnosticsModel::setBacklight(int v)
{
    if (HwIo::instance().backlight().setValue(v)) emit backlightChanged();
}

void DiagnosticsModel::beep(int ms)         { HwIo::instance().buzzer().beep(ms); }
void DiagnosticsModel::holdBuzzer(bool on)  { HwIo::instance().buzzer().setHold(on); }

QVariantList DiagnosticsModel::defaultKeyMap() const
{
    // Live-captured 2026-05-13 from HN00-09Q6 hardware. Index = screen cell:
    //   [J1−, J1+, J2−, J2+, J3−, J3+, J4−, J4+, J5−, J5+, J6−, J6+, J7−, J7+]
    static const int kCodes[14] = {
        62, 47,   //  J1−=KEY_F4, J1+=KEY_V
        5,  60,   //  J2−=KEY_4,  J2+=KEY_F2
        4,  3,    //  J3−=KEY_3,  J3+=KEY_2
        18, 17,   //  J4−=KEY_E,  J4+=KEY_W
        32, 31,   //  J5−=KEY_D,  J5+=KEY_S
        46, 45,   //  J6−=KEY_C,  J6+=KEY_X
        30, 16    //  J7−=KEY_A,  J7+=KEY_Q
    };
    QVariantList out;
    out.reserve(14);
    for (int c : kCodes) out.append(c);
    return out;
}

void DiagnosticsModel::simSetMode(const QString& name)
{
    SwitchMonitor::Mode m = SwitchMonitor::Mode::None;
    if (name.compare("Auto",   Qt::CaseInsensitive) == 0) m = SwitchMonitor::Mode::Auto;
    if (name.compare("Manual", Qt::CaseInsensitive) == 0) m = SwitchMonitor::Mode::Manual;
    if (name.compare("Stop",   Qt::CaseInsensitive) == 0) m = SwitchMonitor::Mode::Stop;
    HwIo::instance().switches().simulateMode(m);
}

void DiagnosticsModel::simSetDeadman(bool s1, bool s2)
{
    HwIo::instance().switches().simulateDeadman(s1, s2);
}

void DiagnosticsModel::simKeyEvent(int code, bool pressed)
{
    HwIo::instance().matrixKeys().simulateKey(code, pressed);
}

QString DiagnosticsModel::plcState() const
{
    switch (HwIo::instance().plc().state()) {
        case PlcLink::State::Disconnected:  return QStringLiteral("Disconnected");
        case PlcLink::State::Connecting:    return QStringLiteral("Connecting");
        case PlcLink::State::Connected:     return QStringLiteral("Connected");
        case PlcLink::State::Reconnecting:  return QStringLiteral("Reconnecting");
        case PlcLink::State::Error:         return QStringLiteral("Error");
    }
    return QStringLiteral("Unknown");
}

QString DiagnosticsModel::plcServerUrl() const
{
    return HwIo::instance().plc().serverUrl();
}

QString DiagnosticsModel::plcLastError() const
{
    return HwIo::instance().plc().lastError();
}

void DiagnosticsModel::plcConnect(const QString& endpointUrl)
{
    HwIo::instance().plc().connectToServer(endpointUrl);
}

void DiagnosticsModel::plcDisconnect()
{
    HwIo::instance().plc().disconnectFromServer();
}

void DiagnosticsModel::plcReadNode(const QString& nodeId)
{
    HwIo::instance().plc().readNode(nodeId);
}

void DiagnosticsModel::plcSubscribeNode(const QString& nodeId)
{
    HwIo::instance().plc().subscribeNode(nodeId);
}

void DiagnosticsModel::plcBrowse()
{
    HwIo::instance().plc().browseNamespace();
}

void DiagnosticsModel::plcWriteNode(const QString& nodeId, const QVariant& value)
{
    HwIo::instance().plc().writeNode(nodeId, value);
}

void DiagnosticsModel::plcWriteBooleanArrayElement(const QString& nodeId, int index, bool value)
{
    HwIo::instance().plc().writeBooleanArrayElement(nodeId, index, value);
}

} // namespace smbq6r
