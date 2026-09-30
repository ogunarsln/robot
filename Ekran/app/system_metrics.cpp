#include "system_metrics.h"

#include <QFile>
#include <QStringList>

#include <sys/sysinfo.h>

namespace smbq6r {

SystemMetrics::SystemMetrics(QObject* parent) : QObject(parent)
{
    timer_.setInterval(1000);
    connect(&timer_, &QTimer::timeout, this, &SystemMetrics::sample);
    sample();
    timer_.start();
}

void SystemMetrics::setSamplingEnabled(bool enabled)
{
    if (samplingEnabled_ == enabled) return;
    samplingEnabled_ = enabled;
    if (enabled) {
        previousTotal_ = 0;
        previousIdle_ = 0;
        sample();
        timer_.start();
    } else {
        timer_.stop();
    }
    emit samplingEnabledChanged();
}

void SystemMetrics::sample()
{
    const int oldCpu = cpuPercent_;
    const int oldGpu = gpuPercent_;
    const int oldRam = ramPercent_;
    const bool oldGpuAvailable = gpuAvailable_;
    QFile stat(QStringLiteral("/proc/stat"));
    if (stat.open(QIODevice::ReadOnly)) {
        const QList<QByteArray> fields = stat.readLine().simplified().split(' ');
        quint64 total = 0;
        quint64 idle = 0;
        for (int i = 1; i < fields.size(); ++i) {
            const quint64 value = fields.at(i).toULongLong();
            total += value;
            if (i == 4 || i == 5) idle += value;
        }
        if (previousTotal_ > 0 && total > previousTotal_) {
            const quint64 totalDelta = total - previousTotal_;
            const quint64 idleDelta = idle - previousIdle_;
            cpuPercent_ = int((totalDelta - idleDelta) * 100 / totalDelta);
        }
        previousTotal_ = total;
        previousIdle_ = idle;
    }

    struct sysinfo memoryInfo {};
    if (::sysinfo(&memoryInfo) == 0 && memoryInfo.totalram > 0) {
        const quint64 total = quint64(memoryInfo.totalram) * memoryInfo.mem_unit;
        const quint64 freeAndBuffers = quint64(memoryInfo.freeram + memoryInfo.bufferram)
                                      * memoryInfo.mem_unit;
        ramPercent_ = int((total - freeAndBuffers) * 100 / total);
    }

    QFile gpu(QStringLiteral("/sys/class/devfreq/ff320000.gpu/load"));
    gpuAvailable_ = gpu.open(QIODevice::ReadOnly);
    if (gpuAvailable_)
        gpuPercent_ = gpu.readAll().trimmed().split('@').value(0).toInt();

    if (cpuPercent_ != oldCpu || gpuPercent_ != oldGpu || ramPercent_ != oldRam
            || gpuAvailable_ != oldGpuAvailable)
        emit metricsChanged();
}

} // namespace smbq6r
