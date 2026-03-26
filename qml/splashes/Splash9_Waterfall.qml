import QtQuick 2.14

SplashBase {
    id: splash

    // Waterfall FFT — color-mapped scrolling spectrum
    Canvas {
        id: waterfallCanvas
        anchors.fill: parent
        z: 10

        property var history: []
        property int maxRows: 0
        property real t: 0

        Component.onCompleted: {
            maxRows = Math.floor((height - 180) / 2);
        }

        Timer {
            interval: 60; running: true; repeat: true
            onTriggered: {
                waterfallCanvas.t += 0.1;
                // Generate a new spectrum line
                var numBins = 128;
                var line = [];
                for (var i = 0; i < numBins; i++) {
                    var base = Math.sin(i * 0.12 + waterfallCanvas.t) * 0.2
                             + Math.sin(i * 0.07 - waterfallCanvas.t * 0.5) * 0.15;
                    var cf1 = Math.exp(-Math.pow((i - 30) / 8, 2)) * 0.7;
                    var cf2 = Math.exp(-Math.pow((i - 70) / 6, 2)) * 0.5;
                    var cf3 = Math.exp(-Math.pow((i - 100) / 10, 2)) * 0.4;
                    line.push(Math.max(0, Math.min(1, 0.05 + base + cf1 + cf2 + cf3 + Math.random() * 0.06)));
                }
                waterfallCanvas.history.unshift(line);
                if (waterfallCanvas.history.length > waterfallCanvas.maxRows) {
                    waterfallCanvas.history.length = waterfallCanvas.maxRows;
                }
                waterfallCanvas.requestPaint();
            }
        }

        function valToColor(v) {
            // Navy -> Blue -> Cyan -> Yellow -> Red -> White
            if (v < 0.15) return "rgb(0, 0, " + Math.floor(60 + v / 0.15 * 100) + ")";
            if (v < 0.3) return "rgb(0, " + Math.floor((v - 0.15) / 0.15 * 180) + ", " + Math.floor(160 + (v - 0.15) / 0.15 * 95) + ")";
            if (v < 0.5) return "rgb(" + Math.floor((v - 0.3) / 0.2 * 255) + ", " + Math.floor(180 + (v - 0.3) / 0.2 * 75) + ", " + Math.floor(255 - (v - 0.3) / 0.2 * 255) + ")";
            if (v < 0.75) return "rgb(255, " + Math.floor(255 - (v - 0.5) / 0.25 * 200) + ", 0)";
            return "rgb(255, " + Math.floor(55 + (v - 0.75) / 0.25 * 200) + ", " + Math.floor((v - 0.75) / 0.25 * 255) + ")";
        }

        onPaint: {
            var ctx = getContext("2d");
            var w = width, h = height;
            ctx.clearRect(0, 0, w, h);

            var ox = 60, oy = 35;
            var pw = w - 110, rowH = 2;

            // Current spectrum on top (line plot)
            var specH = 80;
            ctx.strokeStyle = "#30363d"; ctx.lineWidth = 0.5;
            ctx.strokeRect(ox, oy, pw, specH);

            if (history.length > 0) {
                var curLine = history[0];
                ctx.beginPath(); ctx.strokeStyle = "#da3633"; ctx.lineWidth = 1.5;
                for (var i = 0; i < curLine.length; i++) {
                    var x = ox + i / curLine.length * pw;
                    var y = oy + specH - curLine[i] * specH;
                    if (i === 0) ctx.moveTo(x, y); else ctx.lineTo(x, y);
                }
                ctx.stroke();

                // Fill under curve
                ctx.lineTo(ox + pw, oy + specH);
                ctx.lineTo(ox, oy + specH);
                ctx.closePath();
                ctx.fillStyle = "rgba(218, 54, 51, 0.15)";
                ctx.fill();
            }

            // Waterfall
            var wfOy = oy + specH + 8;
            for (var row = 0; row < history.length; row++) {
                var line2 = history[row];
                for (var i = 0; i < line2.length; i++) {
                    ctx.fillStyle = valToColor(line2[i]);
                    ctx.fillRect(ox + i / line2.length * pw, wfOy + row * rowH, pw / line2.length + 1, rowH);
                }
            }

            // Frequency axis
            ctx.fillStyle = "#8b949e"; ctx.font = "9px Consolas";
            for (var fl = 0; fl <= 8; fl++) {
                ctx.fillText((fl * 125) + "", ox + pw * fl / 8 - 10, wfOy + history.length * rowH + 14);
            }
            ctx.fillText("Frequency (MHz)", ox + pw / 2 - 40, wfOy + history.length * rowH + 28);

            // Time axis (left)
            ctx.fillText("Time", ox - 45, wfOy + 30);
            ctx.fillText("▼", ox - 42, wfOy + 45);

            // Y axis for spectrum
            ctx.fillStyle = "#da3633"; ctx.font = "9px Consolas";
            ctx.fillText("0 dB", 15, oy + 4);
            ctx.fillText("-80 dB", 10, oy + specH);

            // Color bar legend
            var cbX = w - 35, cbY = wfOy, cbH = Math.min(150, history.length * rowH);
            for (var cy = 0; cy < cbH; cy++) {
                ctx.fillStyle = valToColor(1 - cy / cbH);
                ctx.fillRect(cbX, cbY + cy, 12, 1);
            }
            ctx.strokeStyle = "#30363d"; ctx.strokeRect(cbX, cbY, 12, cbH);
            ctx.fillStyle = "#8b949e"; ctx.font = "8px Consolas";
            ctx.fillText("High", cbX - 5, cbY - 4);
            ctx.fillText("Low", cbX - 2, cbY + cbH + 10);

            // Header
            ctx.fillStyle = "#da3633"; ctx.font = "bold 10px Consolas";
            ctx.fillText("WATERFALL FFT  |  SPAN: 1 GHz  |  RBW: 8 MHz  |  128 BINS  |  LIVE", 30, 22);
        }
    }
}
