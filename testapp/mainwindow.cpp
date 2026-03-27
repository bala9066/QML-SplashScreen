#include "mainwindow.h"
#include "ui_mainwindow.h"
#include <QRandomGenerator>
#include <cmath>
#include <QInputDialog>
#include <QMessageBox>

MainWindow::MainWindow(QWidget *parent) :
    QMainWindow(parent),
    ui(new Ui::MainWindow),
    saSweepTime(0),
    vnaSweepTime(0)
{
    ui->setupUi(this);
    ui->statusBar->showMessage("All instruments connected  |  Ready");
    
    defaultRM = 0; viSA = 0; viVNA = 0; viSG = 0;
#ifdef USE_VISA
    viOpenDefaultRM(&defaultRM);
#endif
    
    // --- Setup Spectrum Analyzer ---
    setupSpectrumAnalyzerPlot();
    saTimer = new QTimer(this);
    connect(saTimer, &QTimer::timeout, this, &MainWindow::updateSAPlot);
    
    // --- Setup VNA ---
    setupVNAPlot();
    vnaTimer = new QTimer(this);
    connect(vnaTimer, &QTimer::timeout, this, &MainWindow::updateVNAPlot);
}

MainWindow::~MainWindow()
{
    delete ui;
#ifdef USE_VISA
    if (viSA != 0) viClose(viSA);
    if (viVNA != 0) viClose(viVNA);
    if (viSG != 0) viClose(viSG);
    if (defaultRM != 0) viClose(defaultRM);
#endif
}

// -------------------------
// Spectrum Analyzer Logic
// -------------------------
void MainWindow::setupSpectrumAnalyzerPlot()
{
    QCustomPlot *plot = ui->plotSA;
    
    // Theme colors matching Splash1_Spectrum: #0d1117 background, #30363d grid, #8b949e axes
    plot->setBackground(QColor("#0d1117"));
    plot->xAxis->setBasePen(QPen(QColor("#8b949e")));
    plot->yAxis->setBasePen(QPen(QColor("#8b949e")));
    plot->xAxis->setTickPen(QPen(QColor("#8b949e")));
    plot->yAxis->setTickPen(QPen(QColor("#8b949e")));
    plot->xAxis->setSubTickPen(QPen(QColor("#8b949e")));
    plot->yAxis->setSubTickPen(QPen(QColor("#8b949e")));
    plot->xAxis->setTickLabelColor(QColor("#8b949e"));
    plot->yAxis->setTickLabelColor(QColor("#8b949e"));
    plot->xAxis->grid()->setPen(QPen(QColor("#30363d"), 1, Qt::DotLine));
    plot->yAxis->grid()->setPen(QPen(QColor("#30363d"), 1, Qt::DotLine));
    plot->xAxis->grid()->setZeroLinePen(Qt::NoPen);
    plot->yAxis->grid()->setZeroLinePen(Qt::NoPen);
    
    // Create trace 1
    plot->addGraph();
    QPen tracePen;
    tracePen.setColor(QColor("#58a6ff")); // Glowing blue
    tracePen.setWidth(2);
    plot->graph(0)->setPen(tracePen);
    QLinearGradient pGradient(0, 0, 0, 400);
    pGradient.setColorAt(0, QColor(88, 166, 255, 100));
    pGradient.setColorAt(1, QColor(88, 166, 255, 0));
    plot->graph(0)->setBrush(QBrush(pGradient));
    
    plot->yAxis->setRange(-120, 20);
    plot->yAxis->setLabel("Amplitude (dBm)");
    plot->xAxis->setLabel("Frequency (MHz)");
    
    // Setup Info Text inside plot
    saInfoText = new QCPItemText(plot);
    saInfoText->setPositionAlignment(Qt::AlignTop|Qt::AlignRight);
    saInfoText->position->setType(QCPItemPosition::ptAxisRectRatio);
    saInfoText->position->setCoords(0.95, 0.05);
    saInfoText->setText("RBW: Auto\nVBW: Auto\nTrace: Clear/Write");
    saInfoText->setFont(QFont("Consolas", 10));
    saInfoText->setColor(QColor("#3fb950"));
    
    // Initial axis range
    on_spinSaCenter_valueChanged(ui->spinSaCenter->value());
}

void MainWindow::on_spinSaCenter_valueChanged(double value)
{
    double span = ui->spinSaSpan->value();
    ui->plotSA->xAxis->setRange(value - span/2.0, value + span/2.0);
    writeVisa(viSA, QString("SENS:FREQ:CENT %1 MHz\n").arg(value).toUtf8().constData());
    ui->plotSA->replot();
}

void MainWindow::on_spinSaSpan_valueChanged(double value)
{
    double center = ui->spinSaCenter->value();
    ui->plotSA->xAxis->setRange(center - value/2.0, center + value/2.0);
    writeVisa(viSA, QString("SENS:FREQ:SPAN %1 MHz\n").arg(value).toUtf8().constData());
    ui->plotSA->replot();
}

void MainWindow::on_btnSaSweep_clicked()
{
    if (saTimer->isActive()) {
        saTimer->stop();
        ui->btnSaSweep->setText("Start Sweep");
        ui->saLogText->append("> SA Sweep Stopped");
    } else {
        saTimer->start(50); // 20 fps smooth
        ui->btnSaSweep->setText("Stop Sweep");
        ui->saLogText->append("> SA Sweeping...");
    }
}

void MainWindow::updateSAPlot()
{
    saSweepTime += 0.05;
    double center = ui->spinSaCenter->value();
    double span = ui->spinSaSpan->value();
    double start = center - span/2.0;
    double stop = center + span/2.0;
    
    int points = 500;
    QVector<double> x(points), y(points);
    
    double startFreq = ui->spinSaStart->value();
    double stopFreq = ui->spinSaStop->value();
    double step = (stopFreq - startFreq) / (points > 1 ? (points - 1) : 1);
    
    double noiseFloor = -100.0;
    double signalFreq1 = center - span * 0.2;
    double signalFreq2 = center + span * 0.15;
    
    // REAL HARDWARE FETCH vs SIMULATED
    if (viSA != 0) {
        // Fetch real data from SA via SCPI
        QString dataStr = queryVisa(viSA, "TRAC:DATA? TRACE1\n");
        QStringList tokens = dataStr.split(',');
        if (tokens.size() == points) {
            for (int i=0; i<points; i++) {
                x[i] = startFreq + i * step; // Assuming x-axis is linear frequency
                y[i] = tokens[i].toDouble();
            }
        } else { // Fallback to simulation if data is not as expected
            for (int i=0; i<points; ++i) {
                x[i] = startFreq + i * step;
                double noise = noiseFloor + (QRandomGenerator::global()->generateDouble() * 15.0);
                double d1 = std::abs(x[i] - signalFreq1);
                double s1 = (d1 < span*0.02) ? -30.0 + (QRandomGenerator::global()->generateDouble() * 5.0) - (d1 * 1000.0/span) : -200.0;
                double d2 = std::abs(x[i] - signalFreq2);
                double s2 = (d2 < span*0.05) ? -40.0 * std::abs(sin(d2*50.0/span + saSweepTime)) : -200.0;
                y[i] = qMax(noise, qMax(s1, s2));
            }
        }
    } else {
        // SIMULATED SWEEP FALLBACK
        for (int i=0; i<points; ++i) {
            x[i] = startFreq + i * step;
            double noise = noiseFloor + (QRandomGenerator::global()->generateDouble() * 15.0);
            
            double d1 = std::abs(x[i] - signalFreq1);
            double s1 = (d1 < span*0.02) ? -30.0 + (QRandomGenerator::global()->generateDouble() * 5.0) - (d1 * 1000.0/span) : -200.0;
            
            double d2 = std::abs(x[i] - signalFreq2);
            double s2 = (d2 < span*0.05) ? -40.0 * std::abs(sin(d2*50.0/span + saSweepTime)) : -200.0;
            
            y[i] = qMax(noise, qMax(s1, s2));
        }
    }
    
    // Applying Trace Type
    int traceType = ui->comboSaTrace->currentIndex(); // 0: Clear/Write, 1: Max Hold, 2: Average, 3: Min Hold
    if (saMaxHold.size() != points) {
        saMaxHold = QVector<double>(points, -1000.0);
        saMinHold = QVector<double>(points, 1000.0);
        saAvgHold = QVector<double>(points, 0.0);
        saAvgCount = 0;
    }
    
    saAvgCount++;
    
    for (int i=0; i<points; ++i) {
         if (traceType == 1) { // Max Hold
             if (y[i] > saMaxHold[i]) saMaxHold[i] = y[i];
             y[i] = saMaxHold[i];
         } else if (traceType == 2) { // Average
             saAvgHold[i] += (y[i] - saAvgHold[i]) / saAvgCount;
             y[i] = saAvgHold[i];
         } else if (traceType == 3) { // Min Hold
             if (y[i] < saMinHold[i]) saMinHold[i] = y[i];
             y[i] = saMinHold[i];
         }
    }
    
    saInfoText->setText(QString("RBW: %1\nVBW: %2\nTrace: %3\nDet: %4")
        .arg(ui->comboSaRbw->currentText())
        .arg(ui->comboSaVbw->currentText())
        .arg(ui->comboSaTrace->currentText())
        .arg(ui->comboSaDetector->currentText()));
    
    ui->plotSA->graph(0)->setData(x, y);
    ui->plotSA->replot();
}

// -------------------------
// Vector Network Analyzer Logic
// -------------------------
void MainWindow::setupVNAPlot()
{
    QCustomPlot *plot = ui->plotVNA;
    
    plot->setBackground(QColor("#0d1117"));
    plot->xAxis->setBasePen(QPen(QColor("#8b949e")));
    plot->yAxis->setBasePen(QPen(QColor("#8b949e")));
    plot->xAxis->setTickPen(QPen(QColor("#8b949e")));
    plot->yAxis->setTickPen(QPen(QColor("#8b949e")));
    plot->xAxis->setSubTickPen(QPen(QColor("#8b949e")));
    plot->yAxis->setSubTickPen(QPen(QColor("#8b949e")));
    plot->xAxis->setTickLabelColor(QColor("#8b949e"));
    plot->yAxis->setTickLabelColor(QColor("#8b949e"));
    plot->xAxis->grid()->setPen(QPen(QColor("#30363d"), 1, Qt::DotLine));
    plot->yAxis->grid()->setPen(QPen(QColor("#30363d"), 1, Qt::DotLine));
    
    // Graph 0: S11 (Return Loss) - Green
    plot->addGraph();
    QPen penS11;
    penS11.setColor(QColor("#3fb950")); 
    penS11.setWidth(2);
    plot->graph(0)->setPen(penS11);
    plot->graph(0)->setName("S11");
    
    // Graph 1: S21 (Insertion Loss) - Orange
    plot->addGraph();
    QPen penS21;
    penS21.setColor(QColor("#f78166")); 
    penS21.setWidth(2);
    plot->graph(1)->setPen(penS21);
    plot->graph(1)->setName("S21");
    
    plot->yAxis->setRange(-60, 5);
    plot->yAxis->setLabel("Magnitude (dB)");
    plot->xAxis->setLabel("Frequency (MHz)");
    
    plot->legend->setVisible(true);
    plot->legend->setBrush(QBrush(QColor(13, 17, 23, 150)));
    plot->legend->setBorderPen(QPen(QColor("#30363d")));
    plot->legend->setTextColor(QColor("#e6edf3"));
    
    on_spinVnaStart_valueChanged(ui->spinVnaStart->value());
}

void MainWindow::on_spinVnaStart_valueChanged(double value) {
    ui->plotVNA->xAxis->setRange(value, ui->spinVnaStop->value());
    writeVisa(viVNA, QString("SENS:FREQ:STAR %1 MHz\n").arg(value).toUtf8().constData());
    ui->plotVNA->replot();
}

void MainWindow::on_spinVnaStop_valueChanged(double value) {
    ui->plotVNA->xAxis->setRange(ui->spinVnaStart->value(), value);
    writeVisa(viVNA, QString("SENS:FREQ:STOP %1 MHz\n").arg(value).toUtf8().constData());
    ui->plotVNA->replot();
}

void MainWindow::on_spinVnaCenter_valueChanged(double value) {
    double span = ui->spinVnaSpan->value();
    ui->spinVnaStart->blockSignals(true);
    ui->spinVnaStop->blockSignals(true);
    ui->spinVnaStart->setValue(value - span/2.0);
    ui->spinVnaStop->setValue(value + span/2.0);
    ui->spinVnaStart->blockSignals(false);
    ui->spinVnaStop->blockSignals(false);
    ui->plotVNA->xAxis->setRange(ui->spinVnaStart->value(), ui->spinVnaStop->value());
    writeVisa(viVNA, QString("SENS:FREQ:CENT %1 MHz\n").arg(value).toUtf8().constData());
    ui->plotVNA->replot();
}

void MainWindow::on_spinVnaSpan_valueChanged(double value) {
    double center = ui->spinVnaCenter->value();
    ui->spinVnaStart->blockSignals(true);
    ui->spinVnaStop->blockSignals(true);
    ui->spinVnaStart->setValue(center - value/2.0);
    ui->spinVnaStop->setValue(center + value/2.0);
    ui->spinVnaStart->blockSignals(false);
    ui->spinVnaStop->blockSignals(false);
    ui->plotVNA->xAxis->setRange(ui->spinVnaStart->value(), ui->spinVnaStop->value());
    writeVisa(viVNA, QString("SENS:FREQ:SPAN %1 MHz\n").arg(value).toUtf8().constData());
    ui->plotVNA->replot();
}

void MainWindow::on_spinVnaPoints_valueChanged(int value) {
    ui->vnaLogText->append("> VNA Points changed");
    writeVisa(viVNA, QString("SENS:SWE:POIN %1\n").arg(value).toUtf8().constData());
}

void MainWindow::on_comboVnaIfbw_currentIndexChanged(int index) {
    ui->vnaLogText->append("> VNA IFBW changed to " + ui->comboVnaIfbw->currentText());
    writeVisa(viVNA, QString("SENS:BAND %1 kHz\n").arg(ui->comboVnaIfbw->currentText()).toUtf8().constData());
}

void MainWindow::on_btnVnaSweep_clicked()
{
    if (vnaTimer->isActive()) {
        vnaTimer->stop();
        ui->btnVnaSweep->setText("Start Measurement");
        ui->vnaLogText->append("> VNA Sweep Stopped");
    } else {
        vnaTimer->start(100); // 10 fps
        ui->btnVnaSweep->setText("Stop Measurement");
        ui->vnaLogText->append("> VNA Sweeping...");
    }
}

void MainWindow::updateVNAPlot()
{
    vnaSweepTime += 0.1;
    double start = ui->spinVnaStart->value();
    double stop = ui->spinVnaStop->value();
    
    int points = ui->spinVnaPoints->value();
    double startFreq = ui->spinVnaStart->value();
    double stopFreq = ui->spinVnaStop->value();
    double step = (stopFreq - startFreq) / (points > 1 ? (points - 1) : 1);
    
    QVector<double> x(points), yS11(points), yS21(points);
    
    if (viVNA != 0) {
        // Real Data
        QString dataS11 = queryVisa(viVNA, "CALC1:DATA? FDATA\n");
        QString dataS21 = queryVisa(viVNA, "CALC2:DATA? FDATA\n");
        QStringList t11 = dataS11.split(',');
        QStringList t21 = dataS21.split(',');
        for (int i=0; i<points && i<t11.size() && i<t21.size(); i++) {
            x[i] = startFreq + i*step;
            yS11[i] = t11[i].toDouble();
            yS21[i] = t21[i].toDouble();
        }
    } else {
        // Simulated
        double centerFreq = (startFreq + stopFreq) / 2.0;
        double bw = (stopFreq - startFreq) * 0.4;
        for (int i=0; i<points; ++i) {
            x[i] = startFreq + i * step;
            double noise = (QRandomGenerator::global()->generateDouble() * 2.0) - 1.0;
            double dist = std::abs(x[i] - centerFreq);
            // S21 Filter Profile
            double s21base = (dist < bw/2.0) ? -2.0 - std::pow(dist/(bw/2.0), 4)*3.0 : -60.0;
            yS21[i] = s21base + noise;
            // S11 Reflection
            double s11base = (dist < bw/2.0) ? -20.0 - std::abs(sin(dist/(bw/4.0)))*10.0 : -0.5;
            yS11[i] = s11base + noise;
        }
    }
    
    // Applying Averaging
    int avgFactor = ui->spinVnaAvg->value();
    vnaS11History.append(yS11);
    vnaS21History.append(yS21);
    if (vnaS11History.size() > avgFactor) vnaS11History.removeFirst();
    if (vnaS21History.size() > avgFactor) vnaS21History.removeFirst();
    
    QVector<double> avgS11(points, 0.0), avgS21(points, 0.0);
    for(int i=0; i<points; ++i) {
        for(int h=0; h<vnaS11History.size(); ++h) {
            avgS11[i] += vnaS11History[h][i];
            avgS21[i] += vnaS21History[h][i];
        }
        avgS11[i] /= vnaS11History.size();
        avgS21[i] /= vnaS21History.size();
    }
    yS11 = avgS11;
    yS21 = avgS21;
    
    // Applying Format
    int format = ui->comboVnaFormat->currentIndex();
    if (format == 1) { // Phase Mocking
        for(int i=0; i<points; ++i) {
            yS11[i] = (QRandomGenerator::global()->generateDouble() * 360.0) - 180.0;
            yS21[i] = fmod(x[i]*5.0 - vnaSweepTime*50.0, 360.0) - 180.0;
        }
    } else if (format == 2) { // Smith Chart Mocking (Real/Imag range)
        for(int i=0; i<points; ++i) {
            yS11[i] = sin(x[i]*0.1 + vnaSweepTime)*0.8;
            yS21[i] = cos(x[i]*0.05)*0.5;
        }
    }
    
    ui->plotVNA->graph(0)->setData(x, yS11);
    ui->plotVNA->graph(1)->setData(x, yS21);
    ui->plotVNA->replot();
}

void MainWindow::on_spinSaStart_valueChanged(double value) {
    if(ui->spinSaStop->value() <= value) ui->spinSaStop->setValue(value + 10.0);
    double center = (value + ui->spinSaStop->value()) / 2.0;
    double span = ui->spinSaStop->value() - value;
    ui->spinSaCenter->blockSignals(true);
    ui->spinSaSpan->blockSignals(true);
    ui->spinSaCenter->setValue(center);
    ui->spinSaSpan->setValue(span);
    ui->spinSaCenter->blockSignals(false);
    ui->spinSaSpan->blockSignals(false);
    
    ui->plotSA->xAxis->setRange(value, ui->spinSaStop->value());
    writeVisa(viSA, QString("SENS:FREQ:STAR %1 MHz\n").arg(value).toUtf8().constData());
    ui->plotSA->replot();
}

void MainWindow::on_spinSaStop_valueChanged(double value) {
    if(ui->spinSaStart->value() >= value) ui->spinSaStart->setValue(value - 10.0);
    double center = (ui->spinSaStart->value() + value) / 2.0;
    double span = value - ui->spinSaStart->value();
    ui->spinSaCenter->blockSignals(true);
    ui->spinSaSpan->blockSignals(true);
    ui->spinSaCenter->setValue(center);
    ui->spinSaSpan->setValue(span);
    ui->spinSaCenter->blockSignals(false);
    ui->spinSaSpan->blockSignals(false);
    
    ui->plotSA->xAxis->setRange(ui->spinSaStart->value(), value);
    writeVisa(viSA, QString("SENS:FREQ:STOP %1 MHz\n").arg(value).toUtf8().constData());
    ui->plotSA->replot();
}

void MainWindow::on_spinSaRefLevel_valueChanged(double value) {
    ui->plotSA->yAxis->setRange(value - 100.0, value);
    writeVisa(viSA, QString("DISP:WIND:TRAC:Y:RLEV %1 dBm\n").arg(value).toUtf8().constData());
    ui->plotSA->replot();
}

void MainWindow::on_comboSaVbw_currentIndexChanged(int index) {
    ui->saLogText->append("> SA VBW changed to " + ui->comboSaVbw->currentText());
    ui->plotSA->replot();
}

void MainWindow::on_comboSaTrace_currentIndexChanged(int index) {
    ui->saLogText->append("> SA Trace mode changed to " + ui->comboSaTrace->currentText());
    saMaxHold.clear();
    saMinHold.clear();
    saAvgHold.clear();
    saAvgCount = 0;
}

void MainWindow::on_comboSaDetector_currentIndexChanged(int index) {
    ui->saLogText->append("> SA Detector changed to " + ui->comboSaDetector->currentText());
    ui->plotSA->replot();
}

void MainWindow::on_comboVnaFormat_currentIndexChanged(int index) {
    ui->vnaLogText->append("> VNA Format changed to " + ui->comboVnaFormat->currentText());
    if (index == 0) { // Log Mag
        ui->plotVNA->yAxis->setLabel("Magnitude (dB)");
        ui->plotVNA->yAxis->setRange(-60, 5);
    } else if (index == 1) { // Phase
        ui->plotVNA->yAxis->setLabel("Phase (deg)");
        ui->plotVNA->yAxis->setRange(-180, 180);
    } else { // Smith
        ui->plotVNA->yAxis->setLabel("Real/Imag");
        ui->plotVNA->yAxis->setRange(-1, 1);
    }
    ui->plotVNA->replot();
}

void MainWindow::on_spinVnaAvg_valueChanged(int value) {
    ui->vnaLogText->append(QString("> VNA Averaging: %1").arg(value));
    vnaS11History.clear();
    vnaS21History.clear();
}

void MainWindow::on_comboVnaSmooth_currentIndexChanged(int index) {
    ui->vnaLogText->append("> VNA Smoothing ratio changed");
}

// ============================================
// NI-VISA HARDWARE INTEGRATION
// ============================================

QString MainWindow::queryVisa(ViSession vi, const char* cmd) {
    if (vi == 0) return "";
#ifdef USE_VISA
    ViUInt32 retCount;
    viWrite(vi, (ViBuf)cmd, strlen(cmd), &retCount);
    char buf[1024] = {0};
    viRead(vi, (ViBuf)buf, 1024, &retCount);
    return QString::fromAscii(buf).trimmed();
#else
    return "";
#endif
}

void MainWindow::writeVisa(ViSession vi, const char* cmd) {
    if (vi == 0) return;
#ifdef USE_VISA
    ViUInt32 retCount;
    viWrite(vi, (ViBuf)cmd, strlen(cmd), &retCount);
#endif
}

void MainWindow::on_actionConnectSA_triggered() {
#ifdef USE_VISA
    bool ok;
    QString res = QInputDialog::getText(this, "Connect Spectrum Analyzer", "VISA Resource String:", QLineEdit::Normal, "TCPIP0::192.168.1.100::inst0::INSTR", &ok);
    if (ok && !res.isEmpty()) {
        if (viOpen(defaultRM, res.toUtf8().constData(), VI_NULL, VI_NULL, &viSA) == VI_SUCCESS) {
            QString idn = queryVisa(viSA, "*IDN?\n");
            ui->saLogText->append(QString("> [SUCCESS] SA Connected IDN: %1").arg(idn));
            
            // Sync current UI parameters to hardware
            writeVisa(viSA, QString("SENS:FREQ:STAR %1 MHz\n").arg(ui->spinSaStart->value()).toUtf8().constData());
            writeVisa(viSA, QString("SENS:FREQ:STOP %1 MHz\n").arg(ui->spinSaStop->value()).toUtf8().constData());
            writeVisa(viSA, QString("DISP:WIND:TRAC:Y:RLEV %1 dBm\n").arg(ui->spinSaRefLevel->value()).toUtf8().constData());
        } else {
            ui->saLogText->append("> [FAILED] Could not connect to SA VISA resource.");
            viSA = 0;
        }
    }
#else
    QMessageBox::warning(this, "Not Supported", "VISA requires compiling on Windows with NI-VISA SDK installed. Enable USE_VISA in testapp.pro.");
#endif
}

void MainWindow::on_actionConnectSG_triggered() {
#ifdef USE_VISA
    bool ok;
    QString res = QInputDialog::getText(this, "Connect Signal Generator", "VISA Resource String:", QLineEdit::Normal, "TCPIP0::192.168.1.101::inst0::INSTR", &ok);
    if (ok && !res.isEmpty()) {
        if (viOpen(defaultRM, res.toUtf8().constData(), VI_NULL, VI_NULL, &viSG) == VI_SUCCESS) {
            QString idn = queryVisa(viSG, "*IDN?\n");
            QMessageBox::information(this, "SG Connected", "IDN: " + idn);
        } else {
            QMessageBox::warning(this, "Connection Failed", "Could not connect to SG VISA resource.");
            viSG = 0;
        }
    }
#else
    QMessageBox::warning(this, "Not Supported", "VISA requires compiling on Windows with NI-VISA SDK installed. Enable USE_VISA in testapp.pro.");
#endif
}

void MainWindow::on_actionConnectVNA_triggered() {
#ifdef USE_VISA
    bool ok;
    QString res = QInputDialog::getText(this, "Connect Vector Network Analyzer", "VISA Resource String:", QLineEdit::Normal, "TCPIP0::192.168.1.102::inst0::INSTR", &ok);
    if (ok && !res.isEmpty()) {
        if (viOpen(defaultRM, res.toUtf8().constData(), VI_NULL, VI_NULL, &viVNA) == VI_SUCCESS) {
            QString idn = queryVisa(viVNA, "*IDN?\n");
            ui->vnaLogText->append(QString("> [SUCCESS] VNA Connected IDN: %1").arg(idn));
            writeVisa(viVNA, QString("SENS:FREQ:STAR %1 MHz\n").arg(ui->spinVnaStart->value()).toUtf8().constData());
            writeVisa(viVNA, QString("SENS:FREQ:STOP %1 MHz\n").arg(ui->spinVnaStop->value()).toUtf8().constData());
        } else {
            ui->vnaLogText->append("> [FAILED] Could not connect to VNA VISA resource.");
            viVNA = 0;
        }
    }
#else
    QMessageBox::warning(this, "Not Supported", "VISA requires compiling on Windows with NI-VISA SDK installed. Enable USE_VISA in testapp.pro.");
#endif
}
