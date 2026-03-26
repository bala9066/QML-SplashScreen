import QtQuick 2.14

SplashBase {
    id: splash

    // RF Propagation — Antenna tower with emanating waves
    Canvas {
        id: rfCanvas
        anchors.fill: parent
        z: 10

        property real t: 0

        Timer {
            interval: 30; running: true; repeat: true
            onTriggered: { rfCanvas.t += 0.06; rfCanvas.requestPaint(); }
        }

        onPaint: {
            var ctx = getContext("2d");
            var w = width, h = height;
            ctx.clearRect(0, 0, w, h);

            var cx = w / 2, baseY = h - 130;

            // Ground line
            ctx.strokeStyle = "#30363d"; ctx.lineWidth = 1;
            ctx.beginPath(); ctx.moveTo(50, baseY); ctx.lineTo(w - 50, baseY); ctx.stroke();
            ctx.fillStyle = "#161b22";
            ctx.fillRect(50, baseY, w - 100, 4);

            // Antenna tower
            var towerH = 200;
            var towerTop = baseY - towerH;
            
            // Tower legs (triangle)
            ctx.strokeStyle = "#484f58"; ctx.lineWidth = 2.5;
            ctx.beginPath();
            ctx.moveTo(cx - 30, baseY); ctx.lineTo(cx, towerTop); ctx.lineTo(cx + 30, baseY);
            ctx.stroke();

            // Cross bars
            for (var cb = 1; cb <= 5; cb++) {
                var cbY = baseY - towerH * cb / 6;
                var cbW = 30 * (1 - cb / 7);
                ctx.lineWidth = 1;
                ctx.beginPath(); ctx.moveTo(cx - cbW, cbY); ctx.lineTo(cx + cbW, cbY); ctx.stroke();
            }

            // Antenna element at top
            ctx.strokeStyle = "#f78166"; ctx.lineWidth = 3;
            ctx.beginPath(); ctx.moveTo(cx, towerTop); ctx.lineTo(cx, towerTop - 25); ctx.stroke();
            ctx.beginPath(); ctx.moveTo(cx - 15, towerTop - 15); ctx.lineTo(cx, towerTop - 25); ctx.lineTo(cx + 15, towerTop - 15); ctx.stroke();

            // Blinking light
            var blink = Math.sin(t * 3) > 0;
            if (blink) {
                ctx.fillStyle = "#da3633";
                ctx.shadowColor = "#da3633"; ctx.shadowBlur = 15;
                ctx.beginPath(); ctx.arc(cx, towerTop - 25, 4, 0, Math.PI * 2); ctx.fill();
                ctx.shadowBlur = 0;
            }

            // RF Waves emanating
            var waveOriginY = towerTop - 15;
            for (var wave = 0; wave < 8; wave++) {
                var waveR = (t * 80 + wave * 50) % 400;
                var waveAlpha = Math.max(0, 1 - waveR / 400);
                
                ctx.strokeStyle = "rgba(247, 129, 102, " + waveAlpha * 0.6 + ")";
                ctx.lineWidth = 2;
                
                // Left wave arc
                ctx.beginPath();
                ctx.arc(cx, waveOriginY, waveR, -Math.PI * 0.7, -Math.PI * 0.3);
                ctx.stroke();
                
                // Right wave arc
                ctx.beginPath();
                ctx.arc(cx, waveOriginY, waveR, -Math.PI * 0.7 + Math.PI, -Math.PI * 0.3 + Math.PI);
                ctx.stroke();
            }

            // Field strength indicator (right side)
            var fsX = w - 80, fsY = 50, fsH = 150;
            ctx.strokeStyle = "#30363d"; ctx.lineWidth = 1;
            ctx.strokeRect(fsX, fsY, 20, fsH);
            var fsFill = (0.5 + Math.sin(t * 0.5) * 0.3) * fsH;
            var fsGrad = ctx.createLinearGradient(fsX, fsY + fsH - fsFill, fsX, fsY + fsH);
            fsGrad.addColorStop(0, "#f78166"); fsGrad.addColorStop(1, "#3fb950");
            ctx.fillStyle = fsGrad;
            ctx.fillRect(fsX + 1, fsY + fsH - fsFill, 18, fsFill);
            ctx.fillStyle = "#8b949e"; ctx.font = "9px Consolas";
            ctx.fillText("FIELD", fsX - 5, fsY - 8);
            ctx.fillText("STR", fsX, fsY - 0);

            // Info text
            ctx.fillStyle = "#f78166"; ctx.font = "bold 10px Consolas";
            ctx.fillText("FREQ: 2.4 GHz  |  PWR: +30 dBm  |  GAIN: 12 dBi  |  PATTERN: Omnidirectional", 30, 22);

            // Small receiver on the right
            var rxX = w - 180, rxY = baseY - 40;
            ctx.strokeStyle = "#58a6ff"; ctx.lineWidth = 1.5;
            ctx.strokeRect(rxX, rxY, 50, 30);
            ctx.fillStyle = "#0d1117"; ctx.fillRect(rxX + 1, rxY + 1, 48, 28);
            ctx.fillStyle = "#58a6ff"; ctx.font = "bold 8px Consolas";
            ctx.fillText("RX", rxX + 18, rxY + 18);
            // RX antenna
            ctx.strokeStyle = "#58a6ff"; ctx.lineWidth = 1.5;
            ctx.beginPath(); ctx.moveTo(rxX + 25, rxY); ctx.lineTo(rxX + 25, rxY - 20); ctx.stroke();
            ctx.beginPath(); ctx.moveTo(rxX + 20, rxY - 15); ctx.lineTo(rxX + 25, rxY - 20); ctx.lineTo(rxX + 30, rxY - 15); ctx.stroke();

            // Signal strength bars at RX
            var rssi = 3 + Math.floor(Math.sin(t * 0.4) * 2);
            for (var bar = 0; bar < 5; bar++) {
                ctx.fillStyle = bar < rssi ? "#58a6ff" : "#21262d";
                ctx.fillRect(rxX + 55 + bar * 6, rxY + 25 - (bar + 1) * 4, 4, (bar + 1) * 4);
            }
        }
    }
}
