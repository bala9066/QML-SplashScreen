#ifndef MAINWINDOW_H
#define MAINWINDOW_H

#include <QMainWindow>
#include <QString>
#include <QTimer>
#include "qcustomplot/qcustomplot.h"
#ifdef USE_VISA
#include <visa.h>
#else
typedef unsigned long ViSession;
typedef unsigned long ViUInt32;
typedef unsigned char* ViBuf;
#define VI_SUCCESS 0
#define VI_NULL 0
#endif

namespace Ui {
class MainWindow;
}

class MainWindow : public QMainWindow
{
    Q_OBJECT

public:
    explicit MainWindow(QWidget *parent = nullptr);
    ~MainWindow();

private slots:
    void setupSpectrumAnalyzerPlot();
    void updateSAPlot();
    void on_btnSaSweep_clicked();
    void on_spinSaCenter_valueChanged(double value);
    void on_spinSaSpan_valueChanged(double value);
    void on_spinSaStart_valueChanged(double value);
    void on_spinSaStop_valueChanged(double value);
    void on_spinSaRefLevel_valueChanged(double value);
    void on_comboSaVbw_currentIndexChanged(int index);
    void on_comboSaTrace_currentIndexChanged(int index);
    void on_comboSaDetector_currentIndexChanged(int index);

    void setupVNAPlot();
    void updateVNAPlot();
    void on_btnVnaSweep_clicked();
    void on_spinVnaStart_valueChanged(double value);
    void on_spinVnaStop_valueChanged(double value);
    void on_spinVnaCenter_valueChanged(double value);
    void on_spinVnaSpan_valueChanged(double value);
    void on_spinVnaPoints_valueChanged(int value);
    void on_comboVnaIfbw_currentIndexChanged(int index);
    void on_comboVnaFormat_currentIndexChanged(int index);
    void on_spinVnaAvg_valueChanged(int value);
    void on_comboVnaSmooth_currentIndexChanged(int index);

    void on_actionConnectSA_triggered();
    void on_actionConnectSG_triggered();
    void on_actionConnectVNA_triggered();

private:
    Ui::MainWindow *ui;
    
    QTimer *saTimer;
    QTimer *vnaTimer;
    
    double saSweepTime;
    double vnaSweepTime;
    
    QCPItemText *saInfoText;
    
    // Feature state
    QVector<double> saMaxHold;
    QVector<double> saMinHold;
    QVector<double> saAvgHold;
    int saAvgCount;

    QList<QVector<double>> vnaS11History;
    QList<QVector<double>> vnaS21History;
    int vnaAvgIndex;

    // Hardware VISA handles
    ViSession defaultRM;
    ViSession viSA;
    ViSession viVNA;
    ViSession viSG;

    QString queryVisa(ViSession vi, const char* cmd);
    void writeVisa(ViSession vi, const char* cmd);
};

#endif // MAINWINDOW_H
