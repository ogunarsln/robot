#pragma once

#include <QQuickFramebufferObject>
#include <QVariantList>

class Robot3DView : public QQuickFramebufferObject
{
    Q_OBJECT
    Q_PROPERTY(QVariantList jointAngles READ jointAngles WRITE setJointAngles NOTIFY jointAnglesChanged)
    Q_PROPERTY(float cameraYaw READ cameraYaw WRITE setCameraYaw NOTIFY cameraChanged)
    Q_PROPERTY(float cameraPitch READ cameraPitch WRITE setCameraPitch NOTIFY cameraChanged)
    Q_PROPERTY(float cameraZoom READ cameraZoom WRITE setCameraZoom NOTIFY cameraChanged)
    Q_PROPERTY(float sceneX READ sceneX WRITE setSceneX NOTIFY cameraChanged)
    Q_PROPERTY(float sceneY READ sceneY WRITE setSceneY NOTIFY cameraChanged)
    Q_PROPERTY(bool toolAxesVisible READ toolAxesVisible WRITE setToolAxesVisible NOTIFY toolAxesVisibleChanged)

public:
    explicit Robot3DView(QQuickItem* parent = nullptr);

    Renderer* createRenderer() const override;
    QVariantList jointAngles() const { return jointAngles_; }
    float cameraYaw() const { return cameraYaw_; }
    float cameraPitch() const { return cameraPitch_; }
    float cameraZoom() const { return cameraZoom_; }
    float sceneX() const { return sceneX_; }
    float sceneY() const { return sceneY_; }
    bool toolAxesVisible() const { return toolAxesVisible_; }

    void setJointAngles(const QVariantList& values);
    void setCameraYaw(float value);
    void setCameraPitch(float value);
    void setCameraZoom(float value);
    void setSceneX(float value);
    void setSceneY(float value);
    void setToolAxesVisible(bool visible);

signals:
    void jointAnglesChanged();
    void cameraChanged();
    void toolAxesVisibleChanged();

private:
    QVariantList jointAngles_{0.0, 0.0, 0.0, 0.0, 0.0, 0.0};
    float cameraYaw_ = -32.0f;
    float cameraPitch_ = 16.0f;
    float cameraZoom_ = 1.0f;
    float sceneX_ = 0.0f;
    float sceneY_ = 0.0f;
    bool toolAxesVisible_ = false;
};
