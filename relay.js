const http = require("http");
const https = require("https");
const fs = require("fs");

const DISCORD_WEBHOOK = "https://discord.com/api/webhooks/1458107091498831942/u_fOgmF1uhg9QFa9uTzfUt-xeFHFO_TQ_YW4jZtDoLu1Z5g3516r65C776kiMDeJ5XjC";
const STATE_FILE = "./1466219759417692242.json";

let messageId = null;

// cargar estado
if (fs.existsSync(STATE_FILE)) {
    try {
        messageId = JSON.parse(fs.readFileSync(STATE_FILE)).id;
    } catch {}
}

function saveMessageId(id) {
    fs.writeFileSync(STATE_FILE, JSON.stringify({ id }));
}

function sendToDiscord(payload) {
    const data = JSON.stringify(payload);

    // editar mensaje
    if (messageId) {
        const url = new URL(DISCORD_WEBHOOK + "/messages/" + messageId);

        const req = https.request(url, {
            method: "PATCH",
            headers: {
                "Content-Type": "application/json",
                "Content-Length": Buffer.byteLength(data),
                "User-Agent": "GMod-Relay/1.0"
            }
        });

        req.write(data);
        req.end();
        return;
    }

    // crear mensaje
    const req = https.request(DISCORD_WEBHOOK + "?wait=true", {
        method: "POST",
        headers: {
            "Content-Type": "application/json",
            "Content-Length": Buffer.byteLength(data),
            "User-Agent": "GMod-Relay/1.0"
        }
    }, res => {
        let body = "";
        res.on("data", c => body += c);
        res.on("end", () => {
            try {
                const json = JSON.parse(body);
                messageId = json.id;
                saveMessageId(messageId);
            } catch {}
        });
    });

    req.write(data);
    req.end();
}

http.createServer((req, res) => {
    if (req.method !== "POST") {
        res.writeHead(405);
        return res.end();
    }

    let body = "";
    req.on("data", c => body += c);
    req.on("end", () => {
        const payload = JSON.parse(body);
        sendToDiscord(payload);
        res.writeHead(200);
        res.end("OK");
    });

}).listen(9001, "127.0.0.1", () => {
    console.log("Relay escuchando en 127.0.0.1:9001");
});
