const http = require("http");
const https = require("https");
const fs = require("fs");

const WEBHOOKS = {
    status:      "https://discord.com/api/webhooks/1458107091498831942/u_fOgmF1uhg9QFa9uTzfUt-xeFHFO_TQ_YW4jZtDoLu1Z5g3516r65C776kiMDeJ5XjC",
    ttt:         "https://discord.com/api/webhooks/1478446064557359265/npHRBZ3xxp58yQDLqcl-4V8tlYyBA8V0Dw1Sr1AD3o9HRnyIKjKkErS-nZKrZnJKOWqP",
    connections: "https://discord.com/api/webhooks/1478446076162871428/WVWHMDnrkao92i6XRQ-yrzcq2OY6V9r3FKiTyNKbFNXrVRQfDd9-qWoNDa7fHWTU_myc",
    bans:        "https://discord.com/api/webhooks/1493001432717066280/TPVsmk5x1r-nB4_2PgpBKuO8yMmYakHuQnqSTMpBCOkxBsqH2zmbKlG1I_sbBFQOFgjO",
};

const STATE_FILES = {
    status: "./state_status.json",
};

const messageIds = {};

for (const [key, file] of Object.entries(STATE_FILES)) {
    if (fs.existsSync(file)) {
        try { messageIds[key] = JSON.parse(fs.readFileSync(file)).id; } catch {}
    }
}

function saveMessageId(key, id) {
    if (STATE_FILES[key]) fs.writeFileSync(STATE_FILES[key], JSON.stringify({ id }));
}

function sendToDiscord(channel, payload, persistent = false) {
    const webhookUrl = WEBHOOKS[channel];
    if (!webhookUrl || webhookUrl.includes("TU_WEBHOOK")) {
        console.warn(`[Relay] Webhook "${channel}" no configurado.`);
        return;
    }

    const data = JSON.stringify(payload);
    const existingId = persistent ? messageIds[channel] : null;

    if (existingId) {
        const req = https.request(`${webhookUrl}/messages/${existingId}`, {
            method: "PATCH",
            headers: {
                "Content-Type": "application/json",
                "Content-Length": Buffer.byteLength(data),
                "User-Agent": "GMod-Relay/1.0"
            }
        }, res => {
            res.resume(); // consumir respuesta aunque no la usemos
            if (res.statusCode === 404) {
                messageIds[channel] = null;
                sendToDiscord(channel, payload, persistent);
            } else if (res.statusCode === 429) {
                // Rate limit — reintentar después del tiempo que indica Discord
                let body = "";
                res.on("data", c => body += c);
                res.on("end", () => {
                    try {
                        const retry = JSON.parse(body).retry_after || 1;
                        console.warn(`[Relay] Rate limit en "${channel}", reintentando en ${retry}s`);
                        setTimeout(() => sendToDiscord(channel, payload, persistent), retry * 1000);
                    } catch {}
                });
            }
        });

        req.on("error", err => {
            console.error(`[Relay] Error PATCH "${channel}": ${err.message}`);
        });

        req.write(data);
        req.end();
        return;
    }

    const req = https.request(`${webhookUrl}?wait=true`, {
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
            if (res.statusCode === 429) {
                try {
                    const retry = JSON.parse(body).retry_after || 1;
                    console.warn(`[Relay] Rate limit en "${channel}", reintentando en ${retry}s`);
                    setTimeout(() => sendToDiscord(channel, payload, persistent), retry * 1000);
                } catch {}
                return;
            }
            try {
                const json = JSON.parse(body);
                if (json.id && persistent) {
                    messageIds[channel] = json.id;
                    saveMessageId(channel, json.id);
                }
            } catch {}
        });
    });

    req.on("error", err => {
        console.error(`[Relay] Error POST "${channel}": ${err.message}`);
    });

    req.write(data);
    req.end();
}

http.createServer((req, res) => {
    if (req.method !== "POST") { res.writeHead(405); return res.end(); }

    let body = "";
    req.on("data", c => body += c);
    req.on("end", () => {
        try {
            const { channel, payload, persistent } = JSON.parse(body);
            if (!channel || !payload) { res.writeHead(400); return res.end("Missing channel or payload"); }
            sendToDiscord(channel, payload, persistent === true);
            res.writeHead(200); res.end("OK");
        } catch (e) {
            res.writeHead(400); res.end("Bad JSON");
        }
    });

    req.on("error", err => {
        console.error(`[Relay] Error en request entrante: ${err.message}`);
    });

}).listen(9001, "127.0.0.1", () => {
    console.log("[Relay] Escuchando en 127.0.0.1:9001");
    console.log("[Relay] Canales:", Object.keys(WEBHOOKS).join(", "));
});

// Captura global por si escapa algún error no manejado — evita el crash
process.on("uncaughtException", err => {
    console.error(`[Relay] uncaughtException: ${err.message}`);
});

process.on("unhandledRejection", (reason) => {
    console.error(`[Relay] unhandledRejection: ${reason}`);
});