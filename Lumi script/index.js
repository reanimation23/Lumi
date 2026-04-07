import { eventSource, event_types } from "../../../../script.js";

let ws = null;

function connectWS() {
    ws = new WebSocket("ws://localhost:9080");
    ws.onclose = () => setTimeout(connectWS, 3000);
    ws.onerror = () => {};
}

eventSource.on(event_types.GENERATION_ENDED, () => {
    const msgs = document.querySelectorAll(".mes_text");
    const last = msgs[msgs.length - 1]?.textContent?.trim() || "";

    const hasSmile = last.includes("(smiles)");
    const hasText = last.replace(/\(smiles\)/g, "").trim().length > 0;

    if (!hasSmile && !hasText) return;

    let sequence = [];

    if (hasSmile && hasText) {
        const smileIdx = last.indexOf("(smiles)");
        const textBefore = last.substring(0, smileIdx).replace(/\(smiles\)/g, "").trim();
        sequence = textBefore.length === 0 ? ["smile", "talking"] : ["talking", "smile"];
    } else if (hasSmile) {
        sequence = ["smile"];
    } else {
        sequence = ["talking"];
    }

    if (ws?.readyState === WebSocket.OPEN) {
        ws.send(sequence.join(","));
    }
});

connectWS();