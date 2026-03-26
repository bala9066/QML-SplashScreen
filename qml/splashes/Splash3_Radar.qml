import QtQuick 2.14

SplashBase {
    id: splash

    // Radar PPI Display
    Canvas {
        id: radarCanvas
        anchors.fill: parent
        z: 10

        property real sweepAngle: 0
        property var targets: []
        property real cx: width / 2
        property real cy: height / 2 - 40
        property real maxR: Math.min(width, height - 160) * 0.4

        Component.onCompleted: {
            // Fixed targets
            for (var i = 0; i < 8; i++) {
                targets.push({
                    angle: Math.random() * 360,
                    dist: 0.2 + Math.random() * 0.7,
                    size: 3 + Math.random() * 3,
                    alpha: 0,
                    id: "TGT-" + (i + 1)
                });
            }
        }

        Timer {
            interval: 25
            running: true; repeat: true
            onTriggered: {
                radarCanvas.sweepAngle = (radarCanvas.sweepAngle + 1.5) % 360;
                // Light up targets near sweep
                for (var i = 0; i < radarCanvas.targets.length; i++) {
                    var t = radarCanvas.targets[i];
                    var diff = Math.abs(radarCanvas.sweepAngle - t.angle);
                    if (diff > 180) diff = 360 - diff;
                    if (diff < 5) t.alpha = 1.0;
                    else t.alpha = Math.max(0, t.alpha - 0.012);
                }
                radarCanvas.requestPaint();
            }
        }

        onPaint: {
            var ctx = getContext("2d");
            ctx.clearRect(0, 0, width, height);

            // Glow background
            var bgGrad = ctx.createRadialGradient(cx, cy, 0, cx, cy, maxR);
            bgGrad.addColorStop(0, "rgba(0, 40, 0, 0.15)");
            bgGrad.addColorStop(1, "rgba(0, 0, 0, 0)");
            ctx.fillStyle = bgGrad;
            ctx.fillRect(0, 0, width, height);

            // Range rings with labels
            for (var r = 1; r <= 5; r++) {
                var rr = maxR * r / 5;
                ctx.strokeStyle = "rgba(63, 185, 80, " + (r === 5 ? 0.4 : 0.15) + ")";
                ctx.lineWidth = r === 5 ? 1.5 : 0.5;
                ctx.beginPath(); ctx.arc(cx, cy, rr, 0, Math.PI * 2); ctx.stroke();
                // Range label
                ctx.fillStyle = "#3fb950"; ctx.font = "9px Consolas";
                ctx.fillText((r * 20) + " NM", cx + rr + 3, cy - 3);
            }

            // Cross hairs with cardinal labels
            ctx.strokeStyle = "rgba(63, 185, 80, 0.2)"; ctx.lineWidth = 0.5;
            for (var a = 0; a < 12; a++) {
                var rad = a * 30 * Math.PI / 180;
                ctx.beginPath();
                ctx.moveTo(cx, cy);
                ctx.lineTo(cx + Math.cos(rad) * maxR, cy + Math.sin(rad) * maxR);
                ctx.stroke();
            }
            ctx.fillStyle = "#3fb950"; ctx.font = "bold 10px Consolas";
            ctx.fillText("N", cx - 3, cy - maxR - 8);
            ctx.fillText("S", cx - 3, cy + maxR + 14);
            ctx.fillText("E", cx + maxR + 6, cy + 4);
            ctx.fillText("W", cx - maxR - 16, cy + 4);

            // Sweep trail (conical gradient)
            var sweepRad = sweepAngle * Math.PI / 180;
            ctx.save();
            ctx.translate(cx, cy);
            ctx.rotate(sweepRad);
            for (var s = 0; s < 30; s++) {
                var sAngle = -s * 1.5 * Math.PI / 180;
                ctx.strokeStyle = "rgba(63, 185, 80, " + (0.5 - s * 0.016) + ")";
                ctx.lineWidth = 2;
                ctx.beginPath();
                ctx.moveTo(0, 0);
                ctx.lineTo(Math.cos(sAngle) * maxR, Math.sin(sAngle) * maxR);
                ctx.stroke();
            }
            ctx.restore();

            // Sweep line
            ctx.strokeStyle = "#3fb950"; ctx.lineWidth = 2;
            ctx.beginPath(); ctx.moveTo(cx, cy);
            ctx.lineTo(cx + Math.cos(sweepRad) * maxR, cy - Math.sin(sweepRad) * maxR);
            ctx.stroke();

            // Targets
            for (var i = 0; i < targets.length; i++) {
                var t = targets[i];
                if (t.alpha <= 0) continue;
                var trad = t.angle * Math.PI / 180;
                var tx = cx + Math.cos(trad) * t.dist * maxR;
                var ty = cy - Math.sin(trad) * t.dist * maxR;

                // Halo
                ctx.fillStyle = "rgba(63, 185, 80, " + t.alpha * 0.3 + ")";
                ctx.beginPath(); ctx.arc(tx, ty, t.size + 8, 0, Math.PI * 2); ctx.fill();
                // Dot
                ctx.fillStyle = "rgba(63, 185, 80, " + t.alpha + ")";
                ctx.beginPath(); ctx.arc(tx, ty, t.size, 0, Math.PI * 2); ctx.fill();
                // Label
                ctx.fillStyle = "rgba(126, 231, 135, " + t.alpha + ")";
                ctx.font = "9px Consolas";
                ctx.fillText(t.id, tx + t.size + 4, ty - 4);
            }

            // Center
            ctx.fillStyle = "#3fb950";
            ctx.beginPath(); ctx.arc(cx, cy, 3, 0, Math.PI * 2); ctx.fill();

            // Info header
            ctx.fillStyle = "#3fb950"; ctx.font = "bold 10px Consolas";
            ctx.fillText("RNG: 100NM  |  MODE: SEARCH  |  AZ: " + sweepAngle.toFixed(0) + "°  |  TARGETS: " + targets.length, 20, 20);
        }
    }
}
