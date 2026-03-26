#ifndef SPLASHWINDOW_H
#define SPLASHWINDOW_H

#include <QDialog>
#include <QStringList>

namespace Ui {
class SplashWindow;
}

class SplashWindow : public QDialog
{
    Q_OBJECT

public:
    explicit SplashWindow(QWidget *parent = nullptr);
    ~SplashWindow();

    /// Set the splash title displayed on the animation (e.g. "RF APPLICATION")
    void setTitle(const QString &title);

    /// Set the status messages that scroll sequentially (e.g. "SG Initializing...", "SG Initialized")
    void setStatusMessages(const QStringList &messages);

    /// Choose which splash animation to show by QML filename.
    /// Available: Splash1_Spectrum, Splash2_Constellation, Splash3_Radar,
    ///            Splash4_Oscilloscope, Splash5_CircuitTrace, Splash6_RFPropagation,
    ///            Splash7_Satellite, Splash8_Waveform, Splash9_Waterfall, Splash10_Network
    void setSplashType(const QString &splashName);

    /// Start the splash animation. Call this after configuring title/messages/type.
    void start();

signals:
    /// Emitted when the splash animation completes all status messages.
    void splashFinished();

private:
    Ui::SplashWindow *ui;
    QString m_title;
    QStringList m_statusMessages;
    QString m_splashSource;
};

#endif // SPLASHWINDOW_H
