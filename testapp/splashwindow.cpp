#include "splashwindow.h"
#include "ui_splashwindow.h"

#include <QQuickWidget>
#include <QQmlContext>
#include <QQmlEngine>
#include <QQuickItem>

SplashWindow::SplashWindow(QWidget *parent) :
    QDialog(parent),
    ui(new Ui::SplashWindow),
    m_title("RF APPLICATION"),
    m_splashSource("qrc:/qml/splashes/Splash3_Radar.qml")
{
    ui->setupUi(this);

    // Frameless, centered, fixed size
    setWindowFlags(Qt::FramelessWindowHint | Qt::WindowStaysOnTopHint | Qt::Dialog);
    setAttribute(Qt::WA_TranslucentBackground, false);
    setFixedSize(900, 560);

    // Default status messages
    m_statusMessages << "SG Initializing..."
                     << "SG Initialized"
                     << "SA Initializing..."
                     << "SA Initialized"
                     << "System Ready";
}

SplashWindow::~SplashWindow()
{
    delete ui;
}

void SplashWindow::setTitle(const QString &title)
{
    m_title = title;
}

void SplashWindow::setStatusMessages(const QStringList &messages)
{
    m_statusMessages = messages;
}

void SplashWindow::setSplashType(const QString &splashName)
{
    m_splashSource = QStringLiteral("qrc:/qml/splashes/%1.qml").arg(splashName);
}

void SplashWindow::start()
{
    // Set context properties BEFORE loading QML
    QQmlContext *ctx = ui->quickWidget->rootContext();
    ctx->setContextProperty("splashTitle", m_title);

    // Convert QStringList to QVariantList for QML
    QVariantList msgList;
    for (const QString &msg : m_statusMessages) {
        msgList.append(msg);
    }
    ctx->setContextProperty("statusMessages", msgList);
    ctx->setContextProperty("splashSource", m_splashSource);

    // Load the SplashLoader QML
    ui->quickWidget->setSource(QUrl(QStringLiteral("qrc:/qml/SplashLoader.qml")));

    // Connect the splashComplete signal from QML
    QQuickItem *rootItem = ui->quickWidget->rootObject();
    if (rootItem) {
        connect(rootItem, SIGNAL(splashComplete()),
                this, SIGNAL(splashFinished()));
        connect(rootItem, SIGNAL(splashComplete()),
                this, SLOT(accept()));
    }

    show();
}
