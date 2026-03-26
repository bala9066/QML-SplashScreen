import QtQuick 2.14

SplashBase {
    id: splash

    // Spectrum Analyzer — animated frequency bars with peak markers and grid
    Canvas {
        id: specCanvas
        anchors.fill: parent
        z: 10

        property var bars: []
        property var peaks: []
        property int numBars: 64

        Component.onCompleted: {
            for (var i = 0; i < numBars; i++) {
                bars.push(0);
                peaks.push(0);
            }
        }

        Timer {
            interval: 50
            running: true; repeat: true
            onTriggered: {
                for (var i = 0; i < specCanvas.numBars; i++) {
                    // Simulate spectrum with multiple peaks
                    var base = Math.sin(i * 0.15 + Date.now() * 0.002) * 0.3
                             + Math.sin(i * 0.08 - Date.now() * 0.001) * 0.2
                             + Math.sin(i * 0.3 + Date.now() * 0.003) * 0.15;
                    // Add some center-frequency humps
                    var cf1 = Math.exp(-Math.pow((i - 15) / 6, 2)) * 0.6;
                    var cf2 = Math.exp(-Math.pow((i - 40) / 8, 2)) * 0.45;
                    var cf3 = Math.exp(-Math.pow((i - 55) / 4, 2)) * 0.35;
                    var val = Math.max(0, Math.min(1, 0.1 + base + cf1 + cf2 + cf3 + Math.random() * 0.08));

                    specCanvas.bars[i] = specCanvas.bars[i] * 0.7 + val * 0.3;
                    // Peak hold
                    if (specCanvas.bars[i] > specCanvas.peaks[i]) {
                        specCanvas.peaks[i] = specCanvas.bars[i];
                    } else {
                        specCanvas.peaks[i] = Math.max(0, specCanvas.peaks[i] - 0.008);
                    }
                }
                specCanvas.requestPaint();
            }
        }

        onPaint: {
            var ctx = getContext("2d");
            var w = width, h = height;
            ctx.clearRect(0, 0, w, h);

            var ox = 60, oy = 30;
            var pw = w - 120, ph = h - 160;

            // Grid
            ctx.strokeStyle = "rgba(48, 54, 61, 0.6)";
            ctx.lineWidth = 0.5;
            for (var gy = 0; gy <= 8; gy++) {
                var yyy = oy + ph * gy / 8;
                ctx.beginPath(); ctx.moveTo(ox, yyy); ctx.lineTo(ox + pw, yyy); ctx.stroke();
            }
            for (var gx = 0; gx <= 10; gx++) {
                var xxx = ox + pw * gx / 10;
                ctx.beginPath(); ctx.moveTo(xxx, oy); ctx.lineTo(xxx, oy + ph); ctx.stroke();
            }

            // Y axis labels
            ctx.fillStyle = "#8b949e"; ctx.font = "10px Consolas";
            for (var yl = 0; yl <= 8; yl++) {
                ctx.fillText((-yl * 10) + " dBm", 10, oy + ph * yl / 8 + 4);
            }

            // X axis labels
            for (var xl = 0; xl <= 10; xl++) {
                ctx.fillText((xl * 100) + " MHz", ox + pw * xl / 10 - 15, oy + ph + 20);
            }

            // Bars
            var barW = pw / numBars - 1;
            for (var i = 0; i < numBars; i++) {
                var bx = ox + i * (pw / numBars);
                var bh = bars[i] * ph;
                var by = oy + ph - bh;

                // Gradient fill per bar
                var grad = ctx.createLinearGradient(bx, by, bx, oy + ph);
                if (bars[i] > 0.75) {
                    grad.addColorStop(0, "#da3633");
                    grad.addColorStop(0.3, "#f78166");
                } else if (bars[i] > 0.5) {
                    grad.addColorStop(0, "#f0883e");
                    grad.addColorStop(0.4, "#58a6ff");
                } else {
                    grad.addColorStop(0, "#58a6ff");
                }
                grad.addColorStop(1, "#1f6feb");
                ctx.fillStyle = grad;
                ctx.fillRect(bx, by, barW, bh);

                // Peak marker
                var peakY = oy + ph - peaks[i] * ph;
                ctx.fillStyle = "#f0883e";
                ctx.fillRect(bx, peakY, barW, 2);
            }

            // Border
            ctx.strokeStyle = "#30363d"; ctx.lineWidth = 1;
            ctx.strokeRect(ox, oy, pw, ph);

            // Header text
            ctx.fillStyle = "#58a6ff"; ctx.font = "bold 11px Consolas";
            ctx.fillText("REF: 0 dBm  |  SPAN: 1000 MHz  |  RBW: 10 MHz  |  VBW: 3 MHz", ox, oy - 10);
        }
    }
}
