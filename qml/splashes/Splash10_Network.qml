import QtQuick 2.14

SplashBase {
    id: splash

    // Network Topology — animated nodes with data packets
    Canvas {
        id: netCanvas
        anchors.fill: parent
        z: 10

        property real t: 0
        property var nodes: []
        property var links: []
        property var packets: []

        Component.onCompleted: {
            var w = width, h = height;
            // Nodes
            nodes = [
                { x: w * 0.5,  y: 60,       label: "CORE\nROUTER", type: "router", color: "#58a6ff" },
                { x: w * 0.2,  y: 160,      label: "SWITCH\nA", type: "switch", color: "#7ee787" },
                { x: w * 0.8,  y: 160,      label: "SWITCH\nB", type: "switch", color: "#7ee787" },
                { x: w * 0.08, y: 290,      label: "SERVER\n01", type: "server", color: "#d2a8ff" },
                { x: w * 0.28, y: 290,      label: "SG", type: "device", color: "#f78166" },
                { x: w * 0.48, y: 290,      label: "SA", type: "device", color: "#f0883e" },
                { x: w * 0.68, y: 290,      label: "VNA", type: "device", color: "#da3633" },
                { x: w * 0.88, y: 290,      label: "SERVER\n02", type: "server", color: "#d2a8ff" },
                { x: w * 0.5,  y: 170,      label: "FIREWALL", type: "firewall", color: "#f0883e" },
            ];
            // Links (node index pairs)
            links = [
                { from: 0, to: 1 }, { from: 0, to: 2 }, { from: 0, to: 8 },
                { from: 1, to: 3 }, { from: 1, to: 4 },
                { from: 8, to: 5 },
                { from: 2, to: 6 }, { from: 2, to: 7 },
            ];
        }

        Timer {
            interval: 30; running: true; repeat: true
            onTriggered: {
                netCanvas.t += 0.03;
                // Spawn packets
                if (Math.random() < 0.08 && netCanvas.links.length > 0) {
                    var li = Math.floor(Math.random() * netCanvas.links.length);
                    var link = netCanvas.links[li];
                    var direction = Math.random() > 0.5;
                    netCanvas.packets.push({
                        from: direction ? link.from : link.to,
                        to: direction ? link.to : link.from,
                        progress: 0,
                        speed: 0.02 + Math.random() * 0.02
                    });
                }
                // Update packets
                for (var i = netCanvas.packets.length - 1; i >= 0; i--) {
                    netCanvas.packets[i].progress += netCanvas.packets[i].speed;
                    if (netCanvas.packets[i].progress >= 1) netCanvas.packets.splice(i, 1);
                }
                netCanvas.requestPaint();
            }
        }

        onPaint: {
            var ctx = getContext("2d");
            var w = width, h = height;
            ctx.clearRect(0, 0, w, h);

            // Draw links
            for (var li = 0; li < links.length; li++) {
                var link = links[li];
                var n1 = nodes[link.from], n2 = nodes[link.to];
                ctx.strokeStyle = "rgba(48, 54, 61, 0.6)"; ctx.lineWidth = 2;
                ctx.beginPath(); ctx.moveTo(n1.x, n1.y); ctx.lineTo(n2.x, n2.y); ctx.stroke();

                // Small data flow dots along the line
                var flowPhase = (t * 2 + li * 0.7) % 1;
                ctx.fillStyle = "rgba(88, 166, 255, 0.2)";
                ctx.beginPath();
                ctx.arc(n1.x + (n2.x - n1.x) * flowPhase, n1.y + (n2.y - n1.y) * flowPhase, 2, 0, Math.PI * 2);
                ctx.fill();
            }

            // Draw packets
            for (var pi = 0; pi < packets.length; pi++) {
                var pk = packets[pi];
                var pn1 = nodes[pk.from], pn2 = nodes[pk.to];
                var px = pn1.x + (pn2.x - pn1.x) * pk.progress;
                var py = pn1.y + (pn2.y - pn1.y) * pk.progress;

                ctx.fillStyle = "#58a6ff";
                ctx.shadowColor = "#58a6ff"; ctx.shadowBlur = 8;
                ctx.beginPath(); ctx.arc(px, py, 4, 0, Math.PI * 2); ctx.fill();
                ctx.shadowBlur = 0;
            }

            // Draw nodes
            for (var ni = 0; ni < nodes.length; ni++) {
                var node = nodes[ni];
                var pulse = Math.sin(t * 2 + ni) * 0.15 + 0.85;

                // Node body
                var nw = 50, nh = 35;
                if (node.type === "router") { nw = 65; nh = 35; }
                if (node.type === "firewall") { nw = 55; nh = 25; }
                if (node.type === "device") { nw = 45; nh = 30; }

                ctx.fillStyle = "#0d1117";
                ctx.strokeStyle = node.color;
                ctx.lineWidth = 1.5;
                ctx.globalAlpha = pulse;

                // Rounded rect
                var rx = node.x - nw / 2, ry = node.y - nh / 2, rr = 6;
                ctx.beginPath();
                ctx.moveTo(rx + rr, ry);
                ctx.lineTo(rx + nw - rr, ry); ctx.arcTo(rx + nw, ry, rx + nw, ry + rr, rr);
                ctx.lineTo(rx + nw, ry + nh - rr); ctx.arcTo(rx + nw, ry + nh, rx + nw - rr, ry + nh, rr);
                ctx.lineTo(rx + rr, ry + nh); ctx.arcTo(rx, ry + nh, rx, ry + nh - rr, rr);
                ctx.lineTo(rx, ry + rr); ctx.arcTo(rx, ry, rx + rr, ry, rr);
                ctx.closePath();
                ctx.fill(); ctx.stroke();

                ctx.globalAlpha = 1;

                // Status LED
                ctx.fillStyle = "#3fb950";
                ctx.beginPath(); ctx.arc(rx + nw - 8, ry + 8, 3, 0, Math.PI * 2); ctx.fill();

                // Label
                ctx.fillStyle = node.color; ctx.font = "bold 8px Consolas";
                var lines = node.label.split("\n");
                for (var l = 0; l < lines.length; l++) {
                    var tw = ctx.measureText(lines[l]).width;
                    ctx.fillText(lines[l], node.x - tw / 2, node.y + l * 10 - (lines.length - 1) * 4);
                }
            }

            // Throughput meters at bottom
            ctx.fillStyle = "#8b949e"; ctx.font = "9px Consolas";
            var throughput = (500 + Math.sin(t) * 200).toFixed(0);
            var latency = (2.5 + Math.sin(t * 1.3) * 1).toFixed(1);
            ctx.fillText("Throughput: " + throughput + " Mbps  |  Latency: " + latency + " ms  |  Packet Loss: 0.01%", 40, h - 115);

            // Header
            ctx.fillStyle = "#56d364"; ctx.font = "bold 10px Consolas";
            ctx.fillText("NETWORK TOPOLOGY  |  8 NODES  |  " + links.length + " LINKS  |  STATUS: ONLINE", 30, 22);
        }
    }
}
