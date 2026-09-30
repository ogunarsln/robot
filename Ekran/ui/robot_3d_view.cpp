#include "robot_3d_view.h"

#include <QFile>
#include <QHash>
#include <QOpenGLBuffer>
#include <QOpenGLFramebufferObject>
#include <QOpenGLShaderProgram>
#include <QOpenGLFunctions>
#include <QMatrix4x4>
#include <QVector3D>
#include <QtMath>

namespace {

struct Vertex {
    QVector3D position;
    QVector3D normal;
};

class RobotRenderer final : public QQuickFramebufferObject::Renderer,
                            protected QOpenGLFunctions
{
public:
    RobotRenderer()
    {
        for (int part = 0; part < 20; ++part)
            loadMesh(QStringLiteral(":/robot/m20/%1.stl").arg(part, 2, 10, QLatin1Char('0')));
        addFloorGrid();
        // X/Y/Z axis bodies and their thicker end markers.
        for (int axis = 0; axis < 3; ++axis)
            addCylinder(9.0f, 360.0f, 24);
        for (int axis = 0; axis < 3; ++axis)
            addCone(30.0f, 85.0f, 24);
        addAxisLabel('X');
        addAxisLabel('Y');
        addAxisLabel('Z');
    }

    ~RobotRenderer() override
    {
        for (Mesh& mesh : meshes)
            mesh.buffer.destroy();
    }

    void synchronize(QQuickFramebufferObject* item) override
    {
        auto* view = static_cast<Robot3DView*>(item);
        const QVariantList values = view->jointAngles();
        for (int i = 0; i < 6; ++i)
            joints[i] = i < values.size() ? values.at(i).toFloat() : 0.0f;
        yaw = view->cameraYaw();
        pitch = view->cameraPitch();
        zoom = view->cameraZoom();
        sceneX = view->sceneX();
        sceneY = view->sceneY();
        toolAxesVisible = view->toolAxesVisible();
    }

    QOpenGLFramebufferObject* createFramebufferObject(const QSize& size) override
    {
        QOpenGLFramebufferObjectFormat format;
        format.setAttachment(QOpenGLFramebufferObject::CombinedDepthStencil);
        // The pendant currently falls back to software OpenGL. Avoid MSAA;
        // 4x multisampling multiplied that software cost by four. Keep native
        // resolution so CAD edges and the floor grid remain crisp.
        format.setSamples(0);
        return new QOpenGLFramebufferObject(size, format);
    }

    void render() override
    {
        if (!initialised)
            initialise();

        glEnable(GL_DEPTH_TEST);
        glEnable(GL_CULL_FACE);
        glClearColor(0.945f, 0.957f, 0.973f, 1.0f);
        glClear(GL_COLOR_BUFFER_BIT | GL_DEPTH_BUFFER_BIT);

        QMatrix4x4 projection;
        const float aspect = framebufferObject()->height() > 0
            ? float(framebufferObject()->width()) / float(framebufferObject()->height()) : 1.0f;
        projection.perspective(34.0f, aspect, 0.05f, 20.0f);

        QMatrix4x4 view;
        // Orbit around the base origin. Translation is deliberately applied
        // before rotation, so dragging never detaches the base from the floor.
        // sceneX/sceneY are screen-space pan offsets. Applying them before
        // camera rotation keeps arrow controls intuitive at every orbit angle.
        view.translate(-0.10f + sceneX, -0.58f + sceneY,
                       -4.15f / qBound(0.55f, zoom, 2.2f));
        view.rotate(pitch, 1.0f, 0.0f, 0.0f);
        view.rotate(yaw, 0.0f, 1.0f, 0.0f);
        QMatrix4x4 model;
        model.setToIdentity();
        // CAD uses Z as up, while the OpenGL camera uses Y as screen-up.
        // Keep the CAD base at the scene origin and change only its basis.
        model.rotate(-90.0f, 1.0f, 0.0f, 0.0f);
        model.scale(0.001f); // STEP geometry is expressed in millimetres.

        const QVector3D fanucYellow(0.94f, 0.72f, 0.025f);
        const QVector3D graphite(0.075f, 0.082f, 0.090f);

        program.bind();
        program.setUniformValue("lightDir", QVector3D(0.3f, -0.5f, 0.82f).normalized());
        for (int i = 0; i < meshes.size(); ++i) {
            // 15-17 are the black lower/upper cable housings. 18-19 are the
            // red boxes requested to be hidden. Structural CAD stays intact.
            if ((i >= 15 && i <= 19))
                continue;
            Mesh& mesh = meshes[i];
            if (!mesh.ready || mesh.count == 0)
                continue;
            QVector3D colour = fanucYellow;
            if ((i >= 2 && i <= 5) || (i >= 7 && i <= 9)
                || i == 14 || i == 15 || i == 16 || i == 17)
                colour = graphite;
            if (i == 20)
                colour = QVector3D(0.57f, 0.63f, 0.70f);
            QMatrix4x4 partModel = model;
            if (i > 0 && i < 20) {
                // The STL solids share one world coordinate system. Build a
                // forward-kinematic transform for each moving solid by
                // rotating around the CAD joint centres. Every downstream
                // link inherits all upstream joint transforms.
                const auto rotateAt = [&partModel](float angle,
                                                   const QVector3D& pivot,
                                                   const QVector3D& axis) {
                    partModel.translate(pivot);
                    partModel.rotate(angle, axis);
                    partModel.translate(-pivot);
                };

                rotateAt(joints[0], QVector3D(0.0f, 0.0f, 308.0f),
                         QVector3D(0.0f, 0.0f, 1.0f));
                if (i >= 6)
                    // The CAD model's second joint axis is opposite to the
                    // PLC/robot Y convention. Invert it only for rendering.
                    rotateAt(-joints[1], QVector3D(0.0f, 0.0f, 450.0f),
                             QVector3D(0.0f, 1.0f, 0.0f));
                if (i >= 10)
                    rotateAt(joints[2], QVector3D(300.0f, -70.0f, 1270.0f),
                             QVector3D(0.0f, 1.0f, 0.0f));
                if (i >= 12)
                    rotateAt(joints[3], QVector3D(650.0f, -70.0f, 1250.0f),
                             QVector3D(1.0f, 0.0f, 0.0f));
                if (i >= 13)
                    rotateAt(joints[4], QVector3D(1095.0f, -30.0f, 910.0f),
                             QVector3D(0.0f, 1.0f, 0.0f));
                if (i >= 14)
                    rotateAt(joints[5], QVector3D(1130.0f, -16.0f, 827.0f),
                             QVector3D(1.0f, 0.0f, 0.0f));
            }
            const QVector3D axisColours[] = {
                QVector3D(0.92f, 0.04f, 0.05f),
                QVector3D(0.03f, 0.70f, 0.16f),
                QVector3D(0.04f, 0.28f, 0.95f)
            };
            const int axis = (i >= 21 && i <= 23) ? i - 21
                           : ((i >= 24 && i <= 26) ? i - 24
                           : ((i >= 27 && i <= 29) ? i - 27 : -1));
            if (axis >= 0) {
                const bool label = i >= 27;
                const bool tip = i >= 24 && !label;
                const float along = tip ? 360.0f : 180.0f;
                const QVector3D origin(-480.0f, -560.0f, 8.0f);
                if (label && axis == 0) {
                    partModel.translate(QVector3D(-55.0f, -560.0f, 14.0f));
                    partModel.rotate(90.0f, 1.0f, 0.0f, 0.0f);
                } else if (label && axis == 1) {
                    partModel.translate(QVector3D(-480.0f, -135.0f, 14.0f));
                    partModel.rotate(90.0f, 1.0f, 0.0f, 0.0f);
                } else if (label) {
                    partModel.translate(QVector3D(-480.0f, -560.0f, 438.0f));
                    partModel.rotate(90.0f, 1.0f, 0.0f, 0.0f);
                } else if (axis == 0) {
                    partModel.translate(origin + QVector3D(along, 0.0f, 0.0f));
                    partModel.rotate(-90.0f, 0.0f, 0.0f, 1.0f);
                } else if (axis == 1) {
                    partModel.translate(origin + QVector3D(0.0f, along, 0.0f));
                } else {
                    partModel.translate(origin + QVector3D(0.0f, 0.0f, along));
                    partModel.rotate(90.0f, 1.0f, 0.0f, 0.0f);
                }
                colour = axisColours[axis];
            }
            program.setUniformValue("mvp", projection * view * partModel);
            program.setUniformValue("model", partModel);
            program.setUniformValue("baseColor", colour);
            mesh.buffer.bind();
            program.enableAttributeArray(0);
            program.enableAttributeArray(1);
            program.setAttributeBuffer(0, GL_FLOAT, offsetof(Vertex, position), 3, sizeof(Vertex));
            program.setAttributeBuffer(1, GL_FLOAT, offsetof(Vertex, normal), 3, sizeof(Vertex));
            if (i >= 27 && i <= 29)
                glDisable(GL_CULL_FACE);
            glDrawArrays(GL_TRIANGLES, 0, mesh.count);
            if (i >= 27 && i <= 29)
                glEnable(GL_CULL_FACE);
            mesh.buffer.release();
        }

        // In TCS mode draw a second coordinate triad at the tool flange.
        // It inherits the complete J1..J6 transform chain, so the axes stay
        // attached to and rotate with the end effector.
        if (toolAxesVisible) {
            QMatrix4x4 toolFrame = model;
            const auto rotateToolAt = [&toolFrame](float angle,
                                                   const QVector3D& pivot,
                                                   const QVector3D& axis) {
                toolFrame.translate(pivot);
                toolFrame.rotate(angle, axis);
                toolFrame.translate(-pivot);
            };
            rotateToolAt(joints[0], QVector3D(0.0f, 0.0f, 308.0f),
                         QVector3D(0.0f, 0.0f, 1.0f));
            rotateToolAt(-joints[1], QVector3D(0.0f, 0.0f, 450.0f),
                         QVector3D(0.0f, 1.0f, 0.0f));
            rotateToolAt(joints[2], QVector3D(300.0f, -70.0f, 1270.0f),
                         QVector3D(0.0f, 1.0f, 0.0f));
            rotateToolAt(joints[3], QVector3D(650.0f, -70.0f, 1250.0f),
                         QVector3D(1.0f, 0.0f, 0.0f));
            rotateToolAt(joints[4], QVector3D(1095.0f, -30.0f, 910.0f),
                         QVector3D(0.0f, 1.0f, 0.0f));
            rotateToolAt(joints[5], QVector3D(1130.0f, -16.0f, 827.0f),
                         QVector3D(1.0f, 0.0f, 0.0f));
            // Put the TCS origin exactly on the J6/flange centre, like
            // RoboDK's tool frame, rather than floating in front of it.
            toolFrame.translate(QVector3D(1130.0f, -16.0f, 827.0f));
            // Project convention: tool Z is perpendicular to the J6 rotary
            // centreline. Because the J6 transform is already inherited
            // above, this radial Z direction rotates together with J6.
            // RoboDK-style tool frame: large enough to remain readable on
            // the pendant and substantially thicker than the floor triad.
            toolFrame.scale(0.75f);

            const QVector3D toolColours[] = {
                QVector3D(0.92f, 0.04f, 0.05f),
                QVector3D(0.03f, 0.70f, 0.16f),
                QVector3D(0.04f, 0.28f, 0.95f)
            };
            // Draw the tool frame as a foreground overlay. Otherwise the Z
            // stem can disappear inside the wrist/flange mesh at common
            // camera angles, even though its mathematical pose is correct.
            glDisable(GL_DEPTH_TEST);
            for (int i = 21; i <= 29; ++i) {
                Mesh& mesh = meshes[i];
                if (!mesh.ready || mesh.count == 0)
                    continue;
                const int axis = (i - 21) % 3;
                const bool tip = i >= 24 && i <= 26;
                const bool label = i >= 27;
                QMatrix4x4 axisModel = toolFrame;
                const float along = tip ? 360.0f : 180.0f;
                if (label && axis == 0) {
                    axisModel.translate(QVector3D(425.0f, 0.0f, 14.0f));
                    axisModel.rotate(90.0f, 1.0f, 0.0f, 0.0f);
                } else if (label && axis == 1) {
                    axisModel.translate(QVector3D(0.0f, 425.0f, 14.0f));
                    axisModel.rotate(90.0f, 1.0f, 0.0f, 0.0f);
                } else if (label) {
                    axisModel.translate(QVector3D(0.0f, 0.0f, 430.0f));
                    axisModel.rotate(90.0f, 1.0f, 0.0f, 0.0f);
                } else if (axis == 0) {
                    axisModel.translate(QVector3D(along, 0.0f, 0.0f));
                    axisModel.rotate(-90.0f, 0.0f, 0.0f, 1.0f);
                } else if (axis == 1) {
                    axisModel.translate(QVector3D(0.0f, along, 0.0f));
                } else {
                    axisModel.translate(QVector3D(0.0f, 0.0f, along));
                    axisModel.rotate(90.0f, 1.0f, 0.0f, 0.0f);
                }
                program.setUniformValue("mvp", projection * view * axisModel);
                program.setUniformValue("model", axisModel);
                program.setUniformValue("baseColor", toolColours[axis]);
                mesh.buffer.bind();
                program.enableAttributeArray(0);
                program.enableAttributeArray(1);
                program.setAttributeBuffer(0, GL_FLOAT, offsetof(Vertex, position), 3, sizeof(Vertex));
                program.setAttributeBuffer(1, GL_FLOAT, offsetof(Vertex, normal), 3, sizeof(Vertex));
                if (label) glDisable(GL_CULL_FACE);
                glDrawArrays(GL_TRIANGLES, 0, mesh.count);
                if (label) glEnable(GL_CULL_FACE);
                mesh.buffer.release();
            }
            glEnable(GL_DEPTH_TEST);
        }

        program.disableAttributeArray(0);
        program.disableAttributeArray(1);
        program.release();
        glDisable(GL_CULL_FACE);
        glDisable(GL_DEPTH_TEST);
    }

private:
    struct Mesh {
        QVector<Vertex> vertices;
        QOpenGLBuffer buffer{QOpenGLBuffer::VertexBuffer};
        int count = 0;
        bool ready = false;
    };

    QVector<Mesh> meshes;
    QOpenGLShaderProgram program;
    bool initialised = false;
    float joints[6]{};
    float yaw = -32.0f;
    float pitch = 16.0f;
    float zoom = 1.0f;
    float sceneX = 0.0f;
    float sceneY = 0.0f;
    bool toolAxesVisible = false;

    static float readFloat(const char* data)
    {
        float value;
        memcpy(&value, data, sizeof(float));
        return value;
    }

    void loadMesh(const QString& path)
    {
        Mesh mesh;
        QFile file(path);
        if (!file.open(QIODevice::ReadOnly)) {
            meshes.push_back(std::move(mesh));
            return;
        }
        const QByteArray data = file.readAll();
        if (data.size() < 84) {
            meshes.push_back(std::move(mesh));
            return;
        }
        quint32 triangleCount = 0;
        memcpy(&triangleCount, data.constData() + 80, sizeof(quint32));
        const quint32 available = quint32((data.size() - 84) / 50);
        triangleCount = qMin(triangleCount, available);
        mesh.vertices.reserve(int(triangleCount * 3));
        const char* cursor = data.constData() + 84;
        for (quint32 triangle = 0; triangle < triangleCount; ++triangle, cursor += 50) {
            QVector3D normal(readFloat(cursor), readFloat(cursor + 4), readFloat(cursor + 8));
            if (normal.lengthSquared() < 0.001f)
                normal = QVector3D(0, 0, 1);
            normal.normalize();
            for (int vertex = 0; vertex < 3; ++vertex) {
                const char* p = cursor + 12 + vertex * 12;
                mesh.vertices.push_back({QVector3D(readFloat(p), readFloat(p + 4), readFloat(p + 8)), normal});
            }
        }

        QHash<QString, QVector<QVector3D>> normalGroups;
        for (const Vertex& vertex : qAsConst(mesh.vertices)) {
            const QVector3D& p = vertex.position;
            const QString key = QString::number(qRound64(p.x() * 100000.0f)) + QLatin1Char('/')
                              + QString::number(qRound64(p.y() * 100000.0f)) + QLatin1Char('/')
                              + QString::number(qRound64(p.z() * 100000.0f));
            normalGroups[key].push_back(vertex.normal);
        }
        for (Vertex& vertex : mesh.vertices) {
            const QVector3D& p = vertex.position;
            const QString key = QString::number(qRound64(p.x() * 100000.0f)) + QLatin1Char('/')
                              + QString::number(qRound64(p.y() * 100000.0f)) + QLatin1Char('/')
                              + QString::number(qRound64(p.z() * 100000.0f));
            QVector3D smooth;
            const QVector<QVector3D>& candidates = normalGroups[key];
            for (const QVector3D& candidate : candidates) {
                if (QVector3D::dotProduct(vertex.normal, candidate) > 0.55f)
                    smooth += candidate;
            }
            if (smooth.lengthSquared() > 0.001f)
                vertex.normal = smooth.normalized();
        }
        meshes.push_back(std::move(mesh));
    }

    void addCylinder(float radius, float depth, int segments)
    {
        Mesh mesh;
        mesh.vertices.reserve(segments * 12);
        const float half = depth * 0.5f;
        for (int i = 0; i < segments; ++i) {
            const float a0 = float(i) * float(2.0 * M_PI) / float(segments);
            const float a1 = float(i + 1) * float(2.0 * M_PI) / float(segments);
            const QVector3D p00(radius * qCos(a0), -half, radius * qSin(a0));
            const QVector3D p01(radius * qCos(a0),  half, radius * qSin(a0));
            const QVector3D p10(radius * qCos(a1), -half, radius * qSin(a1));
            const QVector3D p11(radius * qCos(a1),  half, radius * qSin(a1));
            const QVector3D n0(qCos(a0), 0, qSin(a0));
            const QVector3D n1(qCos(a1), 0, qSin(a1));
            mesh.vertices << Vertex{p00, n0} << Vertex{p10, n1} << Vertex{p11, n1}
                          << Vertex{p00, n0} << Vertex{p11, n1} << Vertex{p01, n0};
            const QVector3D bottom(0, -1, 0), top(0, 1, 0), centreBottom(0, -half, 0), centreTop(0, half, 0);
            mesh.vertices << Vertex{centreBottom, bottom} << Vertex{p10, bottom} << Vertex{p00, bottom}
                          << Vertex{centreTop, top} << Vertex{p01, top} << Vertex{p11, top};
        }
        meshes.push_back(std::move(mesh));
    }

    void addCone(float radius, float depth, int segments)
    {
        Mesh mesh;
        mesh.vertices.reserve(segments * 6);
        const float half = depth * 0.5f;
        const QVector3D apex(0.0f, half, 0.0f);
        const QVector3D baseCentre(0.0f, -half, 0.0f);
        const QVector3D baseNormal(0.0f, -1.0f, 0.0f);
        for (int i = 0; i < segments; ++i) {
            const float a0 = float(i) * float(2.0 * M_PI) / float(segments);
            const float a1 = float(i + 1) * float(2.0 * M_PI) / float(segments);
            const QVector3D p0(radius * float(qCos(a0)), -half, radius * float(qSin(a0)));
            const QVector3D p1(radius * float(qCos(a1)), -half, radius * float(qSin(a1)));
            QVector3D sideNormal = QVector3D::crossProduct(p1 - p0, apex - p0).normalized();
            mesh.vertices << Vertex{p0, sideNormal} << Vertex{p1, sideNormal} << Vertex{apex, sideNormal}
                          << Vertex{baseCentre, baseNormal} << Vertex{p1, baseNormal} << Vertex{p0, baseNormal};
        }
        meshes.push_back(std::move(mesh));
    }

    void addFloorGrid()
    {
        Mesh mesh;
        const float minX = -700.0f, maxX = 1500.0f;
        const float minY = -900.0f, maxY = 900.0f;
        const float width = 5.0f, floorZ = -2.0f;
        const QVector3D normal(0.0f, 0.0f, 1.0f);
        auto quad = [&](float x0, float y0, float x1, float y1) {
            const QVector3D a(x0, y0, floorZ), b(x1, y0, floorZ);
            const QVector3D c(x1, y1, floorZ), d(x0, y1, floorZ);
            mesh.vertices << Vertex{a, normal} << Vertex{b, normal} << Vertex{c, normal}
                          << Vertex{a, normal} << Vertex{c, normal} << Vertex{d, normal};
        };
        for (float x = -600.0f; x <= 1400.0f; x += 200.0f)
            quad(x - width * 0.5f, minY, x + width * 0.5f, maxY);
        for (float y = -800.0f; y <= 800.0f; y += 200.0f)
            quad(minX, y - width * 0.5f, maxX, y + width * 0.5f);
        meshes.push_back(std::move(mesh));
    }

    void addAxisLabel(char letter)
    {
        Mesh mesh;
        const float strokeWidth = 13.0f;
        const QVector3D normal(0.0f, 0.0f, 1.0f);
        auto stroke = [&](float x0, float y0, float x1, float y1) {
            const float dx = x1 - x0, dy = y1 - y0;
            const float length = qSqrt(dx * dx + dy * dy);
            const float px = -dy * strokeWidth * 0.5f / length;
            const float py =  dx * strokeWidth * 0.5f / length;
            const QVector3D a(x0 + px, y0 + py, 0.0f);
            const QVector3D b(x1 + px, y1 + py, 0.0f);
            const QVector3D c(x1 - px, y1 - py, 0.0f);
            const QVector3D d(x0 - px, y0 - py, 0.0f);
            mesh.vertices << Vertex{a, normal} << Vertex{b, normal} << Vertex{c, normal}
                          << Vertex{a, normal} << Vertex{c, normal} << Vertex{d, normal};
        };
        if (letter == 'X') {
            stroke(-34.0f, -42.0f, 34.0f, 42.0f);
            stroke(-34.0f, 42.0f, 34.0f, -42.0f);
        } else if (letter == 'Y') {
            stroke(-34.0f, 42.0f, 0.0f, 3.0f);
            stroke(34.0f, 42.0f, 0.0f, 3.0f);
            stroke(0.0f, 3.0f, 0.0f, -42.0f);
        } else {
            stroke(-34.0f, 42.0f, 34.0f, 42.0f);
            stroke(34.0f, 42.0f, -34.0f, -42.0f);
            stroke(-34.0f, -42.0f, 34.0f, -42.0f);
        }
        meshes.push_back(std::move(mesh));
    }

    void initialise()
    {
        initializeOpenGLFunctions();
        const char* vertexShader =
            "attribute highp vec3 position;\n"
            "attribute highp vec3 normal;\n"
            "uniform highp mat4 mvp;\n"
            "uniform highp mat4 model;\n"
            "varying highp vec3 worldNormal;\n"
            "void main() { worldNormal = normalize((model * vec4(normal, 0.0)).xyz); gl_Position = mvp * vec4(position, 1.0); }\n";
        const char* fragmentShader =
            "varying highp vec3 worldNormal;\n"
            "uniform highp vec3 lightDir;\n"
            "uniform lowp vec3 baseColor;\n"
            "void main() { highp vec3 n = normalize(worldNormal);"
            " highp float d = max(dot(n, lightDir), 0.0);"
            " highp float fill = max(dot(n, normalize(vec3(-0.55, 0.25, 0.35))), 0.0);"
            " highp float rim = pow(1.0 - abs(n.z), 2.2);"
            " highp float shine = pow(max(dot(n, normalize(lightDir + vec3(0.0, 0.0, 1.0))), 0.0), 24.0);"
            " gl_FragColor = vec4(baseColor * (0.34 + 0.55*d + 0.18*fill) + vec3(0.13)*rim + vec3(0.22)*shine, 1.0); }\n";
        program.addShaderFromSourceCode(QOpenGLShader::Vertex, vertexShader);
        program.addShaderFromSourceCode(QOpenGLShader::Fragment, fragmentShader);
        program.bindAttributeLocation("position", 0);
        program.bindAttributeLocation("normal", 1);
        program.link();
        for (Mesh& mesh : meshes) {
            if (mesh.vertices.isEmpty())
                continue;
            mesh.buffer.create();
            mesh.buffer.bind();
            mesh.buffer.allocate(mesh.vertices.constData(), mesh.vertices.size() * int(sizeof(Vertex)));
            mesh.buffer.release();
            mesh.count = mesh.vertices.size();
            mesh.ready = true;
            mesh.vertices.clear();
        }
        initialised = true;
    }
};

} // namespace

Robot3DView::Robot3DView(QQuickItem* parent) : QQuickFramebufferObject(parent)
{
    setMirrorVertically(true);
}

QQuickFramebufferObject::Renderer* Robot3DView::createRenderer() const
{
    return new RobotRenderer;
}

void Robot3DView::setJointAngles(const QVariantList& values)
{
    if (jointAngles_ == values) return;
    jointAngles_ = values; emit jointAnglesChanged(); update();
}

void Robot3DView::setCameraYaw(float value)
{
    if (qFuzzyCompare(cameraYaw_, value)) return;
    cameraYaw_ = value; emit cameraChanged(); update();
}

void Robot3DView::setCameraPitch(float value)
{
    value = qBound(-60.0f, value, 60.0f);
    if (qFuzzyCompare(cameraPitch_, value)) return;
    cameraPitch_ = value; emit cameraChanged(); update();
}

void Robot3DView::setCameraZoom(float value)
{
    value = qBound(0.55f, value, 2.2f);
    if (qFuzzyCompare(cameraZoom_, value)) return;
    cameraZoom_ = value; emit cameraChanged(); update();
}

void Robot3DView::setSceneX(float value)
{
    value = qBound(-1.5f, value, 1.5f);
    if (qFuzzyCompare(sceneX_, value)) return;
    sceneX_ = value; emit cameraChanged(); update();
}

void Robot3DView::setSceneY(float value)
{
    value = qBound(-1.5f, value, 1.5f);
    if (qFuzzyCompare(sceneY_, value)) return;
    sceneY_ = value; emit cameraChanged(); update();
}

void Robot3DView::setToolAxesVisible(bool visible)
{
    if (toolAxesVisible_ == visible) return;
    toolAxesVisible_ = visible;
    emit toolAxesVisibleChanged();
    update();
}
