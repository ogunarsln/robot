#pragma once

#include <QObject>
#include <QTimer>

namespace smbq6r {

class SystemMetrics final : public QObject
{
    Q_OBJECT
    Q_PROPERTY(int cpuPercent READ cpuPercent NOTIFY metricsChanged)
    Q_PROPERTY(int gpuPercent READ gpuPercent NOTIFY metricsChanged)
    Q_PROPERTY(int ramPercent READ ramPercent NOTIFY metricsChanged)
    Q_PROPERTY(bool gpuAvailable READ gpuAvailable NOTIFY metricsChanged)
    Q_PROPERTY(bool samplingEnabled READ samplingEnabled WRITE setSamplingEnabled NOTIFY samplingEnabledChanged)

public:
    explicit SystemMetrics(QObject* parent = nullptr);
    int cpuPercent() const { return cpuPercent_; }
    int gpuPercent() const { return gpuPercent_; }
    int ramPercent() const { return ramPercent_; }
    bool gpuAvailable() const { return gpuAvailable_; }
    bool samplingEnabled() const { return samplingEnabled_; }
    void setSamplingEnabled(bool enabled);

signals:
    void metricsChanged();
    void samplingEnabledChanged();

private slots:
    void sample();

private:
    QTimer timer_;
    quint64 previousTotal_ = 0;
    quint64 previousIdle_ = 0;
    int cpuPercent_ = 0;
    int gpuPercent_ = 0;
    int ramPercent_ = 0;
    bool gpuAvailable_ = false;
    bool samplingEnabled_ = true;
};

} // namespace smbq6r
