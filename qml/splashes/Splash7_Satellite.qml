import QtQuick 2.14

SplashBase {
    id: splash

    // Satellite Communication Link
    Canvas {
        id: satCanvas
        anchors.fill: parent
        z: 10

        property real t: 0
        property real satAngle: -0.3

        Timer {
            interval: 30; running: true; repeat: true
            onTriggered: { satCanvas.t += 0.04; satCanvas.satAngle += 0.003; satCanvas.requestPaint(); }
        }

        onPaint: {
            var ctx = getContext("2d");
            var w = width, h = height;
            ctx.clearRect(0, 0, w, h);

            // Stars
            if (t < 1) { // Only draw stars pattern once since they're static-looking
                ctx.fillStyle = "#e6edf3";
                for (var s = 0; s < 50; s++) {
                    var sx = (Math.sin(s * 127.1) * 0.5 + 0.5) * w;
                    var sy = (Math.cos(s * 311.7) * 0.5 + 0.5) * h * 0.6;
                    ctx.globalAlpha = 0.2 + Math.random() * 0.5;
                    ctx.beginPath(); ctx.arc(sx, sy, 1, 0, Math.PI * 2); ctx.fill();
                }
            }
            ctx.globalAlpha = 1;

            // Earth curve at bottom
            var earthCy = h + 200;
            var earthR = 350;
            var earthGrad = ctx.createRadialGradient(w / 2, earthCy, earthR - 50, w / 2, earthCy, earthR);
            earthGrad.addColorStop(0, "#0d3b66");
            earthGrad.addColorStop(0.7, "#1a5276");
            earthGrad.addColorStop(1, "#0a2a44");
            ctx.fillStyle = earthGrad;
            ctx.beginPath();
            ctx.arc(w / 2, earthCy, earthR, 0, Math.PI * 2);
            ctx.fill();

            // Atmosphere glow
            ctx.strokeStyle = "rgba(88, 166, 255, 0.3)"; ctx.lineWidth = 2;
            ctx.beginPath(); ctx.arc(w / 2, earthCy, earthR + 3, Math.PI + 0.4, Math.PI * 2 - 0.4); ctx.stroke();
            ctx.strokeStyle = "rgba(88, 166, 255, 0.15)"; ctx.lineWidth = 4;
            ctx.beginPath(); ctx.arc(w / 2, earthCy, earthR + 8, Math.PI + 0.5, Math.PI * 2 - 0.5); ctx.stroke();

            // Ground station (left)
            var gsX = w * 0.25, gsY = h - 125;
            // Dish
            ctx.strokeStyle = "#8b949e"; ctx.lineWidth = 2;
            ctx.beginPath();
            ctx.arc(gsX, gsY - 20, 25, -Math.PI * 0.8, -Math.PI * 0.2);
            ctx.stroke();
            // Stand
            ctx.beginPath(); ctx.moveTo(gsX, gsY - 5); ctx.lineTo(gsX, gsY + 15); ctx.stroke();
            ctx.beginPath(); ctx.moveTo(gsX - 12, gsY + 15); ctx.lineTo(gsX + 12, gsY + 15); ctx.stroke();
            ctx.fillStyle = "#58a6ff"; ctx.font = "bold 8px Consolas";
            ctx.fillText("GS-01", gsX - 14, gsY + 28);

            // Ground station (right)
            var gs2X = w * 0.75, gs2Y = h - 125;
            ctx.strokeStyle = "#8b949e"; ctx.lineWidth = 2;
            ctx.beginPath();
            ctx.arc(gs2X, gs2Y - 20, 25, -Math.PI * 0.8, -Math.PI * 0.2);
            ctx.stroke();
            ctx.beginPath(); ctx.moveTo(gs2X, gs2Y - 5); ctx.lineTo(gs2X, gs2Y + 15); ctx.stroke();
            ctx.beginPath(); ctx.moveTo(gs2X - 12, gs2Y + 15); ctx.lineTo(gs2X + 12, gs2Y + 15); ctx.stroke();
            ctx.fillStyle = "#58a6ff"; ctx.font = "bold 8px Consolas";
            ctx.fillText("GS-02", gs2X - 14, gs2Y + 28);

            // Satellite
            var satX = w / 2 + Math.cos(satAngle) * 100;
            var satY = 90 + Math.sin(satAngle) * 20;

            // Solar panels
            ctx.fillStyle = "#1f6feb";
            ctx.fillRect(satX - 40, satY - 5, 25, 12);
            ctx.fillRect(satX + 15, satY - 5, 25, 12);
            // Panel lines
            ctx.strokeStyle = "#58a6ff"; ctx.lineWidth = 0.5;
            for (var pl = 1; pl < 5; pl++) {
                ctx.beginPath(); ctx.moveTo(satX - 40 + pl * 5, satY - 5); ctx.lineTo(satX - 40 + pl * 5, satY + 7); ctx.stroke();
                ctx.beginPath(); ctx.moveTo(satX + 15 + pl * 5, satY - 5); ctx.lineTo(satX + 15 + pl * 5, satY + 7); ctx.stroke();
            }

            // Body
            ctx.fillStyle = "#30363d";
            ctx.fillRect(satX - 8, satY - 8, 16, 18);
            ctx.strokeStyle = "#58a6ff"; ctx.lineWidth = 1;
            ctx.strokeRect(satX - 8, satY - 8, 16, 18);

            // Dish
            ctx.strokeStyle = "#79c0ff"; ctx.lineWidth = 1.5;
            ctx.beginPath();
            ctx.arc(satX, satY + 10, 10, 0.2, Math.PI - 0.2);
            ctx.stroke();

            // Uplink beam (GS1 → Sat)
            var beamPhase = t * 3;
            for (var b = 0; b < 6; b++) {
                var bAlpha = Math.sin(beamPhase + b * 0.5) * 0.3 + 0.3;
                ctx.strokeStyle = "rgba(88, 166, 255, " + Math.max(0, bAlpha) + ")";
                ctx.lineWidth = 1;
                ctx.setLineDash([8, 6]);
                ctx.beginPath();
                var bRatio = b / 6;
                var bx = gsX + (satX - gsX) * bRatio;
                var by = (gsY - 20) + (satY + 10 - gsY + 20) * bRatio;
                ctx.moveTo(bx - 3, by); ctx.lineTo(bx + 3, by);
                ctx.stroke();
            }
            ctx.setLineDash([]);

            // Dotted uplink line
            ctx.strokeStyle = "rgba(88, 166, 255, 0.2)"; ctx.lineWidth = 1;
            ctx.setLineDash([4, 8]);
            ctx.beginPath(); ctx.moveTo(gsX, gsY - 20); ctx.lineTo(satX, satY + 10); ctx.stroke();

            // Downlink line
            ctx.strokeStyle = "rgba(247, 129, 102, 0.2)";
            ctx.beginPath(); ctx.moveTo(satX, satY + 10); ctx.lineTo(gs2X, gs2Y - 20); ctx.stroke();
            ctx.setLineDash([]);

            // Data packets moving along links
            for (var pk = 0; pk < 4; pk++) {
                var pkPhase = (t * 0.8 + pk * 0.25) % 1;
                // Uplink packet
                var upX = gsX + (satX - gsX) * pkPhase;
                var upY = (gsY - 20) + (satY + 10 - gsY + 20) * pkPhase;
                ctx.fillStyle = "#58a6ff"; ctx.shadowColor = "#58a6ff"; ctx.shadowBlur = 6;
                ctx.beginPath(); ctx.arc(upX, upY, 2.5, 0, Math.PI * 2); ctx.fill();

                // Downlink packet
                var dnX = satX + (gs2X - satX) * pkPhase;
                var dnY = (satY + 10) + (gs2Y - 20 - satY - 10) * pkPhase;
                ctx.fillStyle = "#f78166"; ctx.shadowColor = "#f78166";
                ctx.beginPath(); ctx.arc(dnX, dnY, 2.5, 0, Math.PI * 2); ctx.fill();
            }
            ctx.shadowBlur = 0;

            // Labels
            ctx.fillStyle = "#79c0ff"; ctx.font = "bold 10px Consolas";
            ctx.fillText("UPLINK (14 GHz)", gsX + 30, gsY - 50);
            ctx.fillStyle = "#f78166";
            ctx.fillText("DOWNLINK (12 GHz)", gs2X - 90, gs2Y - 50);
            ctx.fillStyle = "#e6edf3"; ctx.font = "bold 9px Consolas";
            ctx.fillText("LEO SAT-7", satX - 25, satY - 20);

            // Link budget info
            ctx.fillStyle = "#79c0ff"; ctx.font = "bold 10px Consolas";
            ctx.fillText("EIRP: 52 dBW  |  ORBIT: LEO 550km  |  LATENCY: 12ms  |  BER: 1e-6", 30, 22);
        }
    }
}
