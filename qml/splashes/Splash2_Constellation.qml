import QtQuick 2.14

SplashBase {
    id: splash

    // QAM Signal Constellation Diagram
    Canvas {
        id: constCanvas
        anchors.fill: parent
        z: 10

        property var points: []
        property real phase: 0

        Timer {
            interval: 40
            running: true; repeat: true
            onTriggered: {
                constCanvas.phase += 0.02;
                // Add new constellation points with noise
                if (constCanvas.points.length < 300) {
                    // 16-QAM ideal positions
                    var positions = [-3,-1,1,3];
                    var ix = positions[Math.floor(Math.random() * 4)];
                    var iy = positions[Math.floor(Math.random() * 4)];
                    // Add Gaussian-ish noise
                    var noise = 0.4;
                    constCanvas.points.push({
                        x: ix + (Math.random() - 0.5) * noise * 2,
                        y: iy + (Math.random() - 0.5) * noise * 2,
                        alpha: 1.0
                    });
                }
                // Fade old points
                for (var i = 0; i < constCanvas.points.length; i++) {
                    constCanvas.points[i].alpha -= 0.003;
                }
                constCanvas.points = constCanvas.points.filter(function(p) { return p.alpha > 0; });
                constCanvas.requestPaint();
            }
        }

        onPaint: {
            var ctx = getContext("2d");
            var w = width, h = height;
            ctx.clearRect(0, 0, w, h);

            var cx = w / 2, cy = h / 2 - 40;
            var scale = Math.min(w, h - 160) / 12;

            // Grid
            ctx.strokeStyle = "rgba(48, 54, 61, 0.4)";
            ctx.lineWidth = 0.5;
            for (var g = -4; g <= 4; g++) {
                ctx.beginPath(); ctx.moveTo(cx + g * scale, cy - 4 * scale); ctx.lineTo(cx + g * scale, cy + 4 * scale); ctx.stroke();
                ctx.beginPath(); ctx.moveTo(cx - 4 * scale, cy + g * scale); ctx.lineTo(cx + 4 * scale, cy + g * scale); ctx.stroke();
            }

            // Axes
            ctx.strokeStyle = "#30363d"; ctx.lineWidth = 1.5;
            ctx.beginPath(); ctx.moveTo(cx - 4.5 * scale, cy); ctx.lineTo(cx + 4.5 * scale, cy); ctx.stroke();
            ctx.beginPath(); ctx.moveTo(cx, cy - 4.5 * scale); ctx.lineTo(cx, cy + 4.5 * scale); ctx.stroke();

            // Axis labels
            ctx.fillStyle = "#8b949e"; ctx.font = "11px Consolas";
            ctx.fillText("In-Phase (I)", cx + 4.5 * scale - 60, cy + 20);
            ctx.save(); ctx.translate(cx - 20, cy - 4.5 * scale + 50); ctx.rotate(-Math.PI/2);
            ctx.fillText("Quadrature (Q)", 0, 0); ctx.restore();

            // Ideal constellation points (16-QAM)
            var positions = [-3,-1,1,3];
            ctx.fillStyle = "rgba(48, 54, 61, 0.8)";
            for (var pi = 0; pi < 4; pi++) {
                for (var qi = 0; qi < 4; qi++) {
                    ctx.beginPath();
                    ctx.arc(cx + positions[pi] * scale, cy + positions[qi] * scale, 4, 0, Math.PI * 2);
                    ctx.fill();
                }
            }

            // Received points
            for (var i = 0; i < points.length; i++) {
                var p = points[i];
                ctx.fillStyle = "rgba(210, 168, 255, " + p.alpha * 0.8 + ")";
                ctx.beginPath();
                ctx.arc(cx + p.x * scale, cy + p.y * scale, 2.5, 0, Math.PI * 2);
                ctx.fill();
            }

            // EVM circle
            ctx.strokeStyle = "rgba(88, 166, 255, 0.3)";
            ctx.lineWidth = 1;
            for (var pi2 = 0; pi2 < 4; pi2++) {
                for (var qi2 = 0; qi2 < 4; qi2++) {
                    ctx.beginPath();
                    ctx.arc(cx + positions[pi2] * scale, cy + positions[qi2] * scale, 0.4 * scale, 0, Math.PI * 2);
                    ctx.stroke();
                }
            }

            // Header
            ctx.fillStyle = "#d2a8ff"; ctx.font = "bold 11px Consolas";
            ctx.fillText("16-QAM CONSTELLATION  |  EVM: " + (3 + Math.sin(phase) * 1.5).toFixed(1) + "%  |  SNR: " + (22 + Math.sin(phase * 0.7) * 2).toFixed(1) + " dB", 50, 25);
        }
    }
}
