package com.linkctrl.desktop;

import javax.imageio.ImageIO;
import javax.swing.*;
import javax.swing.border.EmptyBorder;
import java.awt.*;
import java.awt.event.*;
import java.awt.image.BufferedImage;
import java.io.*;
import java.net.*;
import java.nio.charset.StandardCharsets;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;

/**
 * PC-side live phone screen viewer + touch/key controller.
 * Connects to the local HTTP server running in LINKCTRL Android.
 */
public class PhoneControlPanel {
    private final String base;
    private final String token;
    private final JFrame frame = new JFrame("LINKCTRL - Phone Screen Control");
    private final JLabel screenLabel = new JLabel("", SwingConstants.CENTER);
    private final JLabel status = new JLabel("Connecting...");
    private final JTextField textField = new JTextField();
    private final JToolBar bar = new JToolBar();
    private final JPanel south = new JPanel(new BorderLayout(6, 6));
    private final ExecutorService exec = Executors.newCachedThreadPool();
    private volatile boolean running = true;
    private volatile BufferedImage current;
    private volatile int drawW = 0, drawH = 0, offX = 0, offY = 0;
    private volatile long lastMove = 0;
    private boolean screenOnly = false;

    public PhoneControlPanel(String url, String token, JFrame parent) throws Exception {
        URI u = new URI(url);
        String host = u.getHost();
        if (host == null || !LinkCtrlDesktop.isPrivateLanIp(host) && !"127.0.0.1".equals(host)) {
            throw new IllegalArgumentException("Local network address only (same Wi-Fi/LAN).");
        }
        int port = u.getPort() > 0 ? u.getPort() : 17833;
        this.base = "http://" + host + ":" + port;
        this.token = token;

        frame.setDefaultCloseOperation(JFrame.DISPOSE_ON_CLOSE);
        frame.setSize(460, 850);
        if (parent != null) frame.setLocationRelativeTo(parent);
        frame.getContentPane().setBackground(new Color(0, 0, 0));

        screenLabel.setBackground(new Color(0, 0, 0));
        screenLabel.setOpaque(true);

        makeBar();
        frame.add(bar, BorderLayout.NORTH);
        frame.add(screenLabel, BorderLayout.CENTER);
        south.setBackground(new Color(20, 20, 24));
        south.setBorder(new EmptyBorder(6, 8, 6, 8));
        status.setForeground(new Color(0x9A9AA5));
        south.add(status, BorderLayout.NORTH);
        south.add(textField, BorderLayout.CENTER);
        JButton send = new JButton("Send Text");
        style(send, new Color(0x6A0DAD));
        send.addActionListener(e -> sendText());
        textField.addActionListener(e -> sendText());
        south.add(send, BorderLayout.EAST);
        frame.add(south, BorderLayout.SOUTH);

        installMouse();
        frame.addWindowListener(new WindowAdapter() {
            @Override public void windowClosing(WindowEvent e) { close(); }
        });
        frame.setVisible(true);
        exec.execute(this::pollLoop);
    }

    private void style(AbstractButton b, Color bg) {
        b.setBackground(bg);
        b.setForeground(Color.WHITE);
        b.setFocusPainted(false);
        b.setOpaque(true);
        b.setBorderPainted(false);
    }

    private void makeBar() {
        bar.setBackground(new Color(20, 20, 24));
        bar.setFloatable(false);
        Object[] keys = {
                "Back", "back", "Home", "home", "Recents", "recents",
                "Notifications", "notifications", "Quick", "quick_settings"
        };
        for (int i = 0; i < keys.length; i += 2) {
            final String action = (String) keys[i + 1];
            JButton b = new JButton((String) keys[i]);
            style(b, new Color(0x1C1C22));
            b.addActionListener(e -> post("type=key&key=" + action));
            bar.add(b);
        }
        JButton full = new JButton("Screen Only");
        style(full, new Color(0x008FB3));
        full.addActionListener(e -> setScreenOnly(true));
        bar.add(full);
        JButton close = new JButton("Close");
        style(close, new Color(0x8B1E1E));
        close.addActionListener(e -> close());
        bar.add(close);
    }

    private void setScreenOnly(boolean on) {
        screenOnly = on;
        bar.setVisible(!on);
        south.setVisible(!on);
        if (on) {
            frame.dispose();
            frame.setUndecorated(true);
            frame.setExtendedState(JFrame.MAXIMIZED_BOTH);
        } else {
            frame.dispose();
            frame.setUndecorated(false);
            frame.setExtendedState(JFrame.NORMAL);
            frame.setSize(460, 850);
        }
        frame.setVisible(true);
    }

    private void installMouse() {
        MouseAdapter ma = new MouseAdapter() {
            private boolean down = false;
            private double sx, sy;

            @Override public void mousePressed(MouseEvent e) {
                double[] p = norm(e);
                if (p == null) return;
                down = true; sx = p[0]; sy = p[1];
                post(String.format(java.util.Locale.US, "type=down&x=%.5f&y=%.5f", p[0], p[1]));
            }
            @Override public void mouseDragged(MouseEvent e) {
                if (!down) return;
                double[] p = norm(e);
                if (p == null) return;
                long n = System.currentTimeMillis();
                if (n - lastMove < 45) return;
                lastMove = n;
                post(String.format(java.util.Locale.US, "type=move&x=%.5f&y=%.5f", p[0], p[1]));
            }
            @Override public void mouseReleased(MouseEvent e) {
                if (!down) return;
                down = false;
                double[] p = norm(e);
                if (p != null) post(String.format(java.util.Locale.US, "type=up&x=%.5f&y=%.5f", p[0], p[1]));
            }
            @Override public void mouseWheelMoved(MouseWheelEvent e) {
                double d = e.getWheelRotation() > 0 ? 0.75 : 0.25;
                post(String.format(java.util.Locale.US, "type=swipe&x1=0.5&y1=%.3f&x2=0.5&y2=%.3f&duration=260", d, 1 - d));
            }
            @Override public void mouseClicked(MouseEvent e) {
                if (e.getClickCount() == 2 && screenOnly) setScreenOnly(false);
            }
        };
        screenLabel.addMouseListener(ma);
        screenLabel.addMouseMotionListener(ma);
        frame.getRootPane().registerKeyboardAction(e -> {
            if (screenOnly) setScreenOnly(false);
        }, KeyStroke.getKeyStroke(KeyEvent.VK_ESCAPE, 0), JComponent.WHEN_IN_FOCUSED_WINDOW);
    }

    private double[] norm(MouseEvent e) {
        BufferedImage img = current;
        if (img == null || drawW <= 0 || drawH <= 0) return null;
        double x = (e.getX() - offX) / (double) drawW;
        double y = (e.getY() - offY) / (double) drawH;
        if (x < 0 || y < 0 || x > 1 || y > 1) return null;
        return new double[]{x, y};
    }

    private void sendText() {
        String t = textField.getText();
        if (t.isEmpty()) return;
        textField.setText("");
        try {
            post("type=text&text=" + URLEncoder.encode(t, "UTF-8"));
        } catch (Exception ignored) {}
    }

    private void pollLoop() {
        while (running) {
            try {
                HttpURLConnection c = (HttpURLConnection) new URL(base + "/shot.jpg?token=" + URLEncoder.encode(token, "UTF-8")).openConnection();
                c.setConnectTimeout(2500);
                c.setReadTimeout(2500);
                c.setRequestProperty("Cache-Control", "no-cache");
                int code = c.getResponseCode();
                if (code == 200) {
                    BufferedImage img = ImageIO.read(c.getInputStream());
                    c.disconnect();
                    if (img != null) {
                        current = img;
                        SwingUtilities.invokeLater(() -> repaintFrame(img));
                    }
                } else {
                    c.disconnect();
                    final String msg = code == 401 ? "Unauthorized - check token" : code == 403 ? "Blocked (local/paired only)" : "Waiting for phone (" + code + ")";
                    SwingUtilities.invokeLater(() -> status.setText(msg));
                }
            } catch (Exception e) {
                SwingUtilities.invokeLater(() -> status.setText("Waiting for phone... (" + e.getMessage() + ")"));
            }
            try { Thread.sleep(350); } catch (InterruptedException ignored) {}
        }
    }

    private void repaintFrame(BufferedImage img) {
        int w = screenLabel.getWidth();
        int h = screenLabel.getHeight();
        if (w < 10 || h < 10) return;
        double scale = Math.min(w / (double) img.getWidth(), h / (double) img.getHeight());
        drawW = Math.max(1, (int) (img.getWidth() * scale));
        drawH = Math.max(1, (int) (img.getHeight() * scale));
        offX = (w - drawW) / 2;
        offY = (h - drawH) / 2;
        BufferedImage scaled = new BufferedImage(drawW, drawH, BufferedImage.TYPE_INT_RGB);
        Graphics2D g = scaled.createGraphics();
        g.setRenderingHint(RenderingHints.KEY_INTERPOLATION, RenderingHints.VALUE_INTERPOLATION_BILINEAR);
        g.drawImage(img, 0, 0, drawW, drawH, null);
        g.dispose();
        screenLabel.setIcon(new ImageIcon(scaled));
        status.setText("Live phone screen • " + img.getWidth() + "x" + img.getHeight()
                + (screenOnly ? " • Esc / double-click for controls" : " • click/drag to tap/swipe"));
    }

    private void post(String query) {
        exec.execute(() -> {
            try {
                HttpURLConnection c = (HttpURLConnection) new URL(base + "/event?token=" + URLEncoder.encode(token, "UTF-8")).openConnection();
                c.setRequestMethod("POST");
                c.setDoOutput(true);
                c.setConnectTimeout(2500);
                c.setReadTimeout(2500);
                c.setRequestProperty("Content-Type", "application/x-www-form-urlencoded");
                byte[] body = query.getBytes(StandardCharsets.UTF_8);
                c.getOutputStream().write(body);
                c.getResponseCode();
                c.disconnect();
            } catch (Exception ignored) {}
        });
    }

    public void close() {
        running = false;
        exec.shutdownNow();
        frame.dispose();
    }
}
