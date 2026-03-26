import QtQuick 2.14

SplashBase {
    id: splash

    // Oscilloscope with live waveform, trigger, cursors
    Canvas {
        id: scopeCanvas
        anchors.fill: parent
        z: 10

        property real t: 0

        Timer {
            interval: 30
            running: true; repeat: true
            onTriggered: { scopeCanvas.t += 0.08; scopeCanvas.requestPaint(); }
        }

        onPaint: {
            var ctx = getContext("2d");
            var w = width, h = height;
            ctx.clearRect(0, 0, w, h);

            var ox = 70, oy = 35, pw = w - 130, ph = h - 160;

            // Dark screen background with subtle green tint
            ctx.fillStyle = "#050a05";
            ctx.fillRect(ox, oy, pw, ph);

            // Grid (classic 8×10 scope grid)
            ctx.strokeStyle = "rgba(63, 185, 80, 0.12)";
            ctx.lineWidth = 0.5;
            for (var gx = 0; gx <= 10; gx++) {
                var xx = ox + pw * gx / 10;
                ctx.beginPath(); ctx.moveTo(xx, oy); ctx.lineTo(xx, oy + ph); ctx.stroke();
            }
            for (var gy = 0; gy <= 8; gy++) {
                var yy = oy + ph * gy / 8;
                ctx.beginPath(); ctx.moveTo(ox, yy); ctx.lineTo(ox + pw, yy); ctx.stroke();
            }

            // Center lines (brighter)
            ctx.strokeStyle = "rgba(63, 185, 80, 0.3)"; ctx.lineWidth = 1;
            ctx.beginPath(); ctx.moveTo(ox, oy + ph / 2); ctx.lineTo(ox + pw, oy + ph / 2); ctx.stroke();
            ctx.beginPath(); ctx.moveTo(ox + pw / 2, oy); ctx.lineTo(ox + pw / 2, oy + ph); ctx.stroke();

            // Y axis labels
            ctx.fillStyle = "#f0883e"; ctx.font = "10px Consolas";
            for (var yl = 0; yl <= 8; yl++) {
                var volt = (4 - yl) * 0.5;
                ctx.fillText((volt > 0 ? "+" : "") + volt.toFixed(1) + "V", 15, oy + ph * yl / 8 + 4);
            }

            // X axis labels
            ctx.fillStyle = "#8b949e";
            for (var xl = 0; xl <= 10; xl++) {
                ctx.fillText((xl * 10) + "μs", ox + pw * xl / 10 - 10, oy + ph + 18);
            }

            // Channel 1: Sine wave (yellow-green)
            ctx.beginPath();
            ctx.strokeStyle = "#7ee787"; ctx.lineWidth = 2;
            for (var i = 0; i <= pw; i++) {
                var x = ox + i;
                var freq = 3;
                var y = oy + ph / 2 - Math.sin(t + i * freq * Math.PI * 2 / pw) * ph * 0.35;
                if (i === 0) ctx.moveTo(x, y); else ctx.lineTo(x, y);
            }
            ctx.stroke();

            // Channel 2: Square wave (cyan)
            ctx.beginPath();
            ctx.strokeStyle = "#79c0ff"; ctx.lineWidth = 1.5;
            for (var i = 0; i <= pw; i++) {
                var x = ox + i;
                var sineVal = Math.sin(t * 0.8 + i * 2 * Math.PI * 2 / pw);
                var y = oy + ph / 2 - (sineVal > 0 ? 1 : -1) * ph * 0.2;
                if (i === 0) ctx.moveTo(x, y); else ctx.lineTo(x, y);
            }
            ctx.stroke();

            // Trigger marker
            var trigY = oy + ph / 2;
            ctx.strokeStyle = "#da3633"; ctx.lineWidth = 1;
            ctx.setLineDash([4, 3]);
            ctx.beginPath(); ctx.moveTo(ox, trigY); ctx.lineTo(ox + pw, trigY); ctx.stroke();
            ctx.setLineDash([]);
            ctx.fillStyle = "#da3633"; ctx.font = "bold 9px Consolas";
            ctx.fillText("▶ TRIG", ox + pw + 5, trigY + 3);

            // Border
            ctx.strokeStyle = "#30363d"; ctx.lineWidth = 1.5;
            ctx.strokeRect(ox, oy, pw, ph);

            // Channel labels
            ctx.fillStyle = "#7ee787"; ctx.font = "bold 10px Consolas";
            ctx.fillText("CH1: 500mV/div", ox, oy + ph + 35);
            ctx.fillStyle = "#79c0ff";
            ctx.fillText("CH2: 1V/div", ox + 180, oy + ph + 35);
            ctx.fillStyle = "#8b949e";
            ctx.fillText("TIME: 10μs/div  |  TRIG: CH1 Rising", ox + 340, oy + ph + 35);
        }
    }
}
