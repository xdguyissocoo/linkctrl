package com.linkctrl.desktop;

import com.sun.net.httpserver.HttpExchange;
import com.sun.net.httpserver.HttpHandler;
import com.sun.net.httpserver.HttpServer;

import java.awt.*;
import java.awt.event.InputEvent;
import java.awt.image.BufferedImage;
import java.io.*;
import java.net.InetSocketAddress;
import java.net.URLDecoder;
import java.nio.charset.StandardCharsets;
import java.util.HashMap;
import java.util.Map;
import java.util.concurrent.Executors;
import javax.imageio.ImageIO;

public class ScreenServer {
    private final int port;
    private final String token;
    private HttpServer server;
    private final Robot robot;
    private final Rectangle screenRect;
    private volatile String lastError = "";

    public ScreenServer(int port, String token) throws Exception {
        this.port = port;
        this.token = token;
        this.robot = new Robot();
        Dimension d = Toolkit.getDefaultToolkit().getScreenSize();
        this.screenRect = new Rectangle(0, 0, d.width, d.height);
    }

    public void start() throws IOException {
        server = HttpServer.create(new InetSocketAddress("0.0.0.0", port), 0);
        server.createContext("/", new RootHandler());
        server.createContext("/shot.jpg", new ShotHandler());
        server.createContext("/event", new EventHandler());
        server.createContext("/info", new InfoHandler());
        server.setExecutor(Executors.newCachedThreadPool());
        server.start();
    }

    public void stop() { if (server != null) server.stop(0); }
    public int getPort() { return port; }
    public String getToken() { return token; }

    private boolean auth(HttpExchange ex) {
        String q = ex.getRequestURI().getRawQuery();
        Map<String,String> p = parseQuery(q);
        String t = p.get("token");
        if (t == null) {
            String auth = ex.getRequestHeaders().getFirst("X-LinkCtrl-Token");
            t = auth;
        }
        return token.equals(t);
    }

    private void send(HttpExchange ex, int code, String ct, byte[] body) throws IOException {
        ex.getResponseHeaders().set("Content-Type", ct);
        ex.getResponseHeaders().set("Access-Control-Allow-Origin", "*");
        ex.getResponseHeaders().set("Cache-Control", "no-store");
        ex.sendResponseHeaders(code, body.length);
        OutputStream os = ex.getResponseBody();
        os.write(body);
        os.close();
    }
    private void sendText(HttpExchange ex, int code, String text) throws IOException {
        send(ex, code, "text/plain; charset=utf-8", text.getBytes(StandardCharsets.UTF_8));
    }

    class RootHandler implements HttpHandler {
        public void handle(HttpExchange ex) throws IOException {
            String html = html();
            send(ex, 200, "text/html; charset=utf-8", html.getBytes(StandardCharsets.UTF_8));
        }
    }

    class InfoHandler implements HttpHandler {
        public void handle(HttpExchange ex) throws IOException {
            if (!auth(ex)) { sendText(ex, 401, "unauthorized"); return; }
            sendText(ex, 200, "{\"ok\":true,\"w\":"+screenRect.width+",\"h\":"+screenRect.height+"}");
        }
    }

    class ShotHandler implements HttpHandler {
        public void handle(HttpExchange ex) throws IOException {
            if (!auth(ex)) { sendText(ex, 401, "unauthorized"); return; }
            try {
                BufferedImage img = robot.createScreenCapture(screenRect);
                // scale down for phone bandwidth
                int tw = Math.min(1280, img.getWidth());
                int th = (int) ((long) img.getHeight() * tw / img.getWidth());
                BufferedImage scaled = new BufferedImage(tw, th, BufferedImage.TYPE_INT_RGB);
                Graphics2D g = scaled.createGraphics();
                g.setRenderingHint(RenderingHints.KEY_INTERPOLATION, RenderingHints.VALUE_INTERPOLATION_BILINEAR);
                g.drawImage(img, 0, 0, tw, th, null);
                g.dispose();
                ByteArrayOutputStream baos = new ByteArrayOutputStream();
                ImageIO.write(scaled, "jpg", baos);
                byte[] bytes = baos.toByteArray();
                ex.getResponseHeaders().set("Content-Type", "image/jpeg");
                ex.getResponseHeaders().set("Cache-Control", "no-store");
                ex.getResponseHeaders().set("Access-Control-Allow-Origin", "*");
                ex.sendResponseHeaders(200, bytes.length);
                OutputStream os = ex.getResponseBody();
                os.write(bytes);
                os.close();
            } catch (Throwable t) {
                lastError = t.toString();
                sendText(ex, 500, "capture error: " + t);
            }
        }
    }

    class EventHandler implements HttpHandler {
        public void handle(HttpExchange ex) throws IOException {
            if (!auth(ex)) { sendText(ex, 401, "unauthorized"); return; }
            try {
                String body = readAll(ex.getRequestBody());
                Map<String,String> p = parseQuery(body);
                String type = p.get("type");
                if (type == null) type = "";
                switch (type) {
                    case "move": {
                        Point pt = mapPoint(p);
                        robot.mouseMove(pt.x, pt.y);
                        break;
                    }
                    case "down": {
                        Point pt = mapPoint(p);
                        robot.mouseMove(pt.x, pt.y);
                        robot.mousePress(buttonMask(p.get("btn")));
                        break;
                    }
                    case "up": {
                        Point pt = mapPoint(p);
                        robot.mouseMove(pt.x, pt.y);
                        robot.mouseRelease(buttonMask(p.get("btn")));
                        break;
                    }
                    case "click": {
                        Point pt = mapPoint(p);
                        int mask = buttonMask(p.get("btn"));
                        robot.mouseMove(pt.x, pt.y);
                        robot.mousePress(mask); robot.mouseRelease(mask);
                        break;
                    }
                    case "dblclick": {
                        Point pt = mapPoint(p);
                        int mask = buttonMask(p.get("btn"));
                        robot.mouseMove(pt.x, pt.y);
                        for(int i=0;i<2;i++){ robot.mousePress(mask); robot.mouseRelease(mask); }
                        break;
                    }
                    case "scroll": {
                        int dy = parseInt(p.get("dy"), 0);
                        robot.mouseWheel(dy);
                        break;
                    }
                    case "text": {
                        String text = p.get("text");
                        if (text != null) typeText(text);
                        break;
                    }
                    case "key": {
                        String k = p.get("key");
                        handleKey(k);
                        break;
                    }
                }
                sendText(ex, 200, "ok");
            } catch (Throwable t) {
                sendText(ex, 500, "err:" + t);
            }
        }
    }

    private Point mapPoint(Map<String,String> p) {
        double x = parseDouble(p.get("x"), 0);
        double y = parseDouble(p.get("y"), 0);
        double w = parseDouble(p.get("w"), screenRect.width);
        double h = parseDouble(p.get("h"), screenRect.height);
        int sx = (int) Math.round(x * screenRect.width / Math.max(1.0, w));
        int sy = (int) Math.round(y * screenRect.height / Math.max(1.0, h));
        sx = Math.max(0, Math.min(screenRect.width-1, sx));
        sy = Math.max(0, Math.min(screenRect.height-1, sy));
        return new Point(sx, sy);
    }

    private int buttonMask(String btn) {
        if ("right".equals(btn)) return InputEvent.BUTTON3_DOWN_MASK;
        if ("middle".equals(btn)) return InputEvent.BUTTON2_DOWN_MASK;
        return InputEvent.BUTTON1_DOWN_MASK;
    }

    private void handleKey(String k) {
        if (k == null) return;
        try {
            switch (k) {
                case "Enter": press(java.awt.event.KeyEvent.VK_ENTER); return;
                case "Backspace": press(java.awt.event.KeyEvent.VK_BACK_SPACE); return;
                case "Tab": press(java.awt.event.KeyEvent.VK_TAB); return;
                case "Escape": press(java.awt.event.KeyEvent.VK_ESCAPE); return;
                case "ArrowUp": press(java.awt.event.KeyEvent.VK_UP); return;
                case "ArrowDown": press(java.awt.event.KeyEvent.VK_DOWN); return;
                case "ArrowLeft": press(java.awt.event.KeyEvent.VK_LEFT); return;
                case "ArrowRight": press(java.awt.event.KeyEvent.VK_RIGHT); return;
                case "Home": press(java.awt.event.KeyEvent.VK_HOME); return;
                case "End": press(java.awt.event.KeyEvent.VK_END); return;
                case "Delete": press(java.awt.event.KeyEvent.VK_DELETE); return;
                case "Ctrl+A": combo(java.awt.event.KeyEvent.VK_CONTROL, java.awt.event.KeyEvent.VK_A); return;
                case "Ctrl+C": combo(java.awt.event.KeyEvent.VK_CONTROL, java.awt.event.KeyEvent.VK_C); return;
                case "Ctrl+V": combo(java.awt.event.KeyEvent.VK_CONTROL, java.awt.event.KeyEvent.VK_V); return;
                case "Ctrl+X": combo(java.awt.event.KeyEvent.VK_CONTROL, java.awt.event.KeyEvent.VK_X); return;
                case "Ctrl+Z": combo(java.awt.event.KeyEvent.VK_CONTROL, java.awt.event.KeyEvent.VK_Z); return;
                case "Alt+Tab": combo(java.awt.event.KeyEvent.VK_ALT, java.awt.event.KeyEvent.VK_TAB); return;
                case "Win": press(java.awt.event.KeyEvent.VK_WINDOWS); return;
            }
            if (k.length() == 1) {
                typeText(k);
            }
        } catch (Exception ignored) {}
    }

    private void press(int key) { robot.keyPress(key); robot.keyRelease(key); }
    private void combo(int mod, int key) { robot.keyPress(mod); robot.keyPress(key); robot.keyRelease(key); robot.keyRelease(mod); }

    private void typeText(String text) {
        for (int i = 0; i < text.length(); i++) {
            char c = text.charAt(i);
            typeChar(c);
        }
    }

    private void typeChar(char c) {
        try {
            boolean upper = Character.isUpperCase(c);
            int keyCode = getKeyCode(c);
            if (keyCode == -1) {
                // fallback: clipboard paste for unsupported chars
                pasteChar(c);
                return;
            }
            if (upper) robot.keyPress(java.awt.event.KeyEvent.VK_SHIFT);
            robot.keyPress(keyCode);
            robot.keyRelease(keyCode);
            if (upper) robot.keyRelease(java.awt.event.KeyEvent.VK_SHIFT);
        } catch (Exception e) {
            // ignore
        }
    }

    private void pasteChar(char c) {
        try {
            java.awt.datatransfer.StringSelection sel = new java.awt.datatransfer.StringSelection(String.valueOf(c));
            java.awt.datatransfer.Clipboard cb = Toolkit.getDefaultToolkit().getSystemClipboard();
            java.awt.datatransfer.Transferable old = null;
            try { old = cb.getContents(null); } catch (Exception ignored) {}
            cb.setContents(sel, sel);
            combo(java.awt.event.KeyEvent.VK_CONTROL, java.awt.event.KeyEvent.VK_V);
            Thread.sleep(30);
            if (old != null) { try { cb.setContents(old, null); } catch (Exception ignored) {} }
        } catch (Exception ignored) {}
    }

    private int getKeyCode(char c) {
        char u = Character.toUpperCase(c);
        if (u >= 'A' && u <= 'Z') return java.awt.event.KeyEvent.VK_A + (u - 'A');
        if (u >= '0' && u <= '9') return java.awt.event.KeyEvent.VK_0 + (u - '0');
        switch (c) {
            case ' ': return java.awt.event.KeyEvent.VK_SPACE;
            case '.': return java.awt.event.KeyEvent.VK_PERIOD;
            case ',': return java.awt.event.KeyEvent.VK_COMMA;
            case '-': return java.awt.event.KeyEvent.VK_MINUS;
            case '=': return java.awt.event.KeyEvent.VK_EQUALS;
            case ';': return java.awt.event.KeyEvent.VK_SEMICOLON;
            case ':': return java.awt.event.KeyEvent.VK_SEMICOLON; // shift handled by upper? no
            case '\'': return java.awt.event.KeyEvent.VK_QUOTE;
            case '/': return java.awt.event.KeyEvent.VK_SLASH;
            case '\\': return java.awt.event.KeyEvent.VK_BACK_SLASH;
            case '[': return java.awt.event.KeyEvent.VK_OPEN_BRACKET;
            case ']': return java.awt.event.KeyEvent.VK_CLOSE_BRACKET;
            case '`': return java.awt.event.KeyEvent.VK_BACK_QUOTE;
            case '\n': return java.awt.event.KeyEvent.VK_ENTER;
            case '\t': return java.awt.event.KeyEvent.VK_TAB;
            case '!': case '@': case '#': case '$': case '%': case '^': case '&': case '*': case '(': case ')':
            case '_': case '+': case '{': case '}': case '|': case '"': case '<': case '>': case '?': case '~':
                return shiftedSymbol(c);
        }
        return -1;
    }

    private int shiftedSymbol(char c) {
        switch (c) {
            case '!': return java.awt.event.KeyEvent.VK_1;
            case '@': return java.awt.event.KeyEvent.VK_2;
            case '#': return java.awt.event.KeyEvent.VK_3;
            case '$': return java.awt.event.KeyEvent.VK_4;
            case '%': return java.awt.event.KeyEvent.VK_5;
            case '^': return java.awt.event.KeyEvent.VK_6;
            case '&': return java.awt.event.KeyEvent.VK_7;
            case '*': return java.awt.event.KeyEvent.VK_8;
            case '(': return java.awt.event.KeyEvent.VK_9;
            case ')': return java.awt.event.KeyEvent.VK_0;
            case '_': return java.awt.event.KeyEvent.VK_MINUS;
            case '+': return java.awt.event.KeyEvent.VK_EQUALS;
            case '{': return java.awt.event.KeyEvent.VK_OPEN_BRACKET;
            case '}': return java.awt.event.KeyEvent.VK_CLOSE_BRACKET;
            case '|': return java.awt.event.KeyEvent.VK_BACK_SLASH;
            case '"': return java.awt.event.KeyEvent.VK_QUOTE;
            case '<': return java.awt.event.KeyEvent.VK_COMMA;
            case '>': return java.awt.event.KeyEvent.VK_PERIOD;
            case '?': return java.awt.event.KeyEvent.VK_SLASH;
            case '~': return java.awt.event.KeyEvent.VK_BACK_QUOTE;
        }
        return -1;
    }

    private static String readAll(InputStream is) throws IOException {
        ByteArrayOutputStream baos = new ByteArrayOutputStream();
        byte[] buf = new byte[4096]; int n;
        while ((n = is.read(buf)) >= 0) baos.write(buf, 0, n);
        return new String(baos.toByteArray(), StandardCharsets.UTF_8);
    }

    private static Map<String,String> parseQuery(String q) {
        Map<String,String> m = new HashMap<String,String>();
        if (q == null || q.isEmpty()) return m;
        for (String part : q.split("&")) {
            int i = part.indexOf('=');
            String k = i>=0 ? part.substring(0,i) : part;
            String v = i>=0 ? part.substring(i+1) : "";
            try {
                k = URLDecoder.decode(k, "UTF-8");
                v = URLDecoder.decode(v, "UTF-8");
            } catch (Exception ignored) {}
            m.put(k, v);
        }
        return m;
    }

    private static int parseInt(String s, int def){ try { return Integer.parseInt(s.trim()); } catch(Exception e){ return def; } }
    private static double parseDouble(String s, double def){ try { return Double.parseDouble(s.trim()); } catch(Exception e){ return def; } }

    private String html() {
        return "<!doctype html><html><head><meta charset='utf-8'/>" +
            "<meta name='viewport' content='width=device-width,initial-scale=1,maximum-scale=1,user-scalable=no'/>" +
            "<title>LINKCTRL Remote</title>" +
            "<style>body{margin:0;background:#0a0a0a;color:#f0f0f5;font-family:system-ui,-apple-system,sans-serif;}"+
            ".top{padding:10px 12px;background:#141418;border-bottom:1px solid #2a2a33;position:sticky;top:0;z-index:5;}"+
            ".row{display:flex;gap:8px;flex-wrap:wrap;align-items:center;}"+
            "button{background:#6A0DAD;color:#fff;border:none;border-radius:10px;padding:10px 12px;font-weight:600;}"+
            "button.alt{background:#1c1c22;border:1px solid #3a3a44;}"+
            "button.blue{background:#008FB3;}"+
            "input{background:#1c1c22;color:#fff;border:1px solid #3a3a44;border-radius:10px;padding:10px;min-width:120px;}"+
            "#status{font-size:12px;color:#9a9aa5;margin-top:6px;}"+
            "#wrap{padding:8px;}#screen{width:100%;height:auto;border-radius:10px;border:1px solid #2a2a33;background:#111;touch-action:none;}"+
            ".hint{font-size:12px;color:#9a9aa5;padding:0 10px 10px;}"+
            "</style></head><body>" +
            "<div class='top'><div class='row'>"+
            "<strong style='color:#00D1FF'>LINKCTRL Remote</strong>"+
            "<input id='token' placeholder='Token' style='width:120px'/>"+
            "<button class='blue' onclick='connect()'>Connect</button>"+
            "<button class='alt' onclick='toggleRun()' id='runBtn'>Pause</button>"+
            "</div>"+
            "<div class='row' style='margin-top:8px'>"+
            "<input id='text' placeholder='Type text to send...' style='flex:1;min-width:140px'/>"+
            "<button onclick='sendText()'>Send Text</button>"+
            "</div>"+
            "<div class='row' style='margin-top:8px'>"+
            "<button class='alt' onclick=\"sendKey('Backspace')\">Backspace</button>"+
            "<button class='alt' onclick=\"sendKey('Enter')\">Enter</button>"+
            "<button class='alt' onclick=\"sendKey('Escape')\">Esc</button>"+
            "<button class='alt' onclick=\"sendKey('Tab')\">Tab</button>"+
            "<button class='alt' onclick=\"sendKey('Ctrl+A')\">Ctrl+A</button>"+
            "<button class='alt' onclick=\"sendKey('Ctrl+C')\">Ctrl+C</button>"+
            "<button class='alt' onclick=\"sendKey('Ctrl+V')\">Ctrl+V</button>"+
            "<button class='alt' onclick=\"sendKey('Alt+Tab')\">Alt+Tab</button>"+
            "</div>"+
            "<div id='status'>Enter the token shown on the PC app, then tap Connect.</div></div>"+
            "<div id='wrap'><img id='screen' src='' alt='PC screen will appear here'/></div>"+
            "<div class='hint'>Tap to click. Drag to move mouse. Two-finger scroll may vary by browser; use buttons/keyboard for reliability. For security, use only on your own local network.</div>"+
            "<script>"+
            "let token=''; let running=true; let timer=null; let img=document.getElementById('screen'); let status=document.getElementById('status');"+
            "let lastSend=0;"+
            "function q(name){return document.getElementById(name)}"+
            "function connect(){token=q('token').value.trim(); if(!token){status.textContent='Token required.';return;} status.textContent='Connected. Loading screen...'; if(timer) clearInterval(timer); timer=setInterval(loadFrame, 700); loadFrame(); }"+
            "function toggleRun(){running=!running; q('runBtn').textContent=running?'Pause':'Resume'; status.textContent=running?'Live.':'Paused.'; if(running) loadFrame(); }"+
            "function loadFrame(){ if(!running||!token) return; img.src='/shot.jpg?token='+encodeURIComponent(token)+'&t='+Date.now(); }"+
            "img.addEventListener('load',()=>{ status.textContent='Live screen connected. Tap/click the screen to control.'; });"+
            "img.addEventListener('error',()=>{ if(token) status.textContent='Cannot load screen. Check token/network.'; });"+
            "function posFromEvent(e){ const r=img.getBoundingClientRect(); const t=(e.touches&&e.touches[0])?e.touches[0]:(e.changedTouches&&e.changedTouches[0])?e.changedTouches[0]:e;"+
            " const x=Math.max(0,Math.min(r.width, t.clientX-r.left)); const y=Math.max(0,Math.min(r.height, t.clientY-r.top));"+
            " return {x:x, y:y, w:r.width, h:r.height}; }"+
            "async function sendEvent(params){ if(!token) return; params.token=token; const body=new URLSearchParams(params).toString(); try{ await fetch('/event?token='+encodeURIComponent(token),{method:'POST',headers:{'Content-Type':'application/x-www-form-urlencoded'},body}); }catch(e){} }"+
            "img.addEventListener('click', (e)=>{ const p=posFromEvent(e); sendEvent({type:'click',x:p.x,y:p.y,w:p.w,h:p.h,btn:'left'}); });"+
            "img.addEventListener('dblclick', (e)=>{ const p=posFromEvent(e); sendEvent({type:'dblclick',x:p.x,y:p.y,w:p.w,h:p.h,btn:'left'}); e.preventDefault(); });"+
            "img.addEventListener('contextmenu', (e)=>{ e.preventDefault(); const p=posFromEvent(e); sendEvent({type:'click',x:p.x,y:p.y,w:p.w,h:p.h,btn:'right'}); });"+
            "let dragging=false;"+
            "img.addEventListener('touchstart',(e)=>{ dragging=true; const p=posFromEvent(e); sendEvent({type:'move',x:p.x,y:p.y,w:p.w,h:p.h}); },{passive:false});"+
            "img.addEventListener('touchmove',(e)=>{ if(!dragging) return; e.preventDefault(); const now=Date.now(); if(now-lastSend<80) return; lastSend=now; const p=posFromEvent(e); sendEvent({type:'move',x:p.x,y:p.y,w:p.w,h:p.h}); },{passive:false});"+
            "img.addEventListener('touchend',(e)=>{ dragging=false; const p=posFromEvent(e); sendEvent({type:'click',x:p.x,y:p.y,w:p.w,h:p.h,btn:'left'}); },{passive:false});"+
            "function sendText(){ const t=q('text').value; if(!t) return; sendEvent({type:'text', text:t}); q('text').value=''; }"+
            "function sendKey(k){ sendEvent({type:'key', key:k}); }"+
            "</script></body></html>";
    }
}
