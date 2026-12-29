package fr.portcendre.laloidujade;
import android.app.Activity;
import android.graphics.Color;
import android.os.Bundle;
import android.view.*;
import android.webkit.*;
import java.io.*;
import java.util.*;

/** Fait tourner le jeu embarque, sans reseau, en plein ecran et en paysage. */
public class Jeu extends Activity {
  static final String HOTE = "jeu.local";
  WebView vue;

  @Override protected void onCreate(Bundle b) {
    super.onCreate(b);
    getWindow().addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON | WindowManager.LayoutParams.FLAG_FULLSCREEN);
    ouvre();
  }

  void ouvre() {
    vue = new WebView(this);
    vue.setBackgroundColor(Color.BLACK);
    vue.setOverScrollMode(View.OVER_SCROLL_NEVER);
    vue.setVerticalScrollBarEnabled(false);
    vue.setHorizontalScrollBarEnabled(false);
    vue.setHapticFeedbackEnabled(false);
    vue.setLongClickable(false);
    vue.setOnLongClickListener(new View.OnLongClickListener() { public boolean onLongClick(View v) { return true; } });
    WebSettings s = vue.getSettings();
    s.setJavaScriptEnabled(true);
    s.setDomStorageEnabled(true);
    s.setMediaPlaybackRequiresUserGesture(false);
    s.setAllowFileAccess(false);
    s.setAllowContentAccess(false);
    s.setTextZoom(100);
    s.setSupportZoom(false);
    vue.setRendererPriorityPolicy(WebView.RENDERER_PRIORITY_IMPORTANT, false);
    vue.setWebViewClient(new Client());
    setContentView(vue);
    cacheBarres();
    vue.loadUrl("https://" + HOTE + "/index.html");
  }

  class Client extends WebViewClient {
    @Override public WebResourceResponse shouldInterceptRequest(WebView v, WebResourceRequest r) {
      String p = r.getUrl().getPath();
      if (HOTE.equals(r.getUrl().getHost()) && p != null && !p.contains("..")) {
        try {
          InputStream f = getAssets().open("web" + ("/".equals(p) ? "/index.html" : p));
          Map<String, String> h = new HashMap<String, String>();
          h.put("Cache-Control", "no-store");
          return new WebResourceResponse(type(p), texte(p) ? "utf-8" : null, 200, "OK", h, f);
        } catch (IOException e) { /* absent : 404 ci-dessous */ }
      }
      return new WebResourceResponse("text/plain", "utf-8", 404, "Absent", new HashMap<String, String>(), new ByteArrayInputStream(new byte[0]));
    }
    @Override public boolean shouldOverrideUrlLoading(WebView v, WebResourceRequest r) { return !HOTE.equals(r.getUrl().getHost()); }
    // memoire coupee par le telephone : on relance le jeu (la sauvegarde est gardee) au lieu de planter
    @Override public boolean onRenderProcessGone(WebView v, RenderProcessGoneDetail d) {
      if (v == vue) { ((ViewGroup) v.getParent()).removeView(v); v.destroy(); ouvre(); }
      return true;
    }
  }

  static boolean texte(String p) { return p.endsWith(".js") || p.endsWith(".css") || p.endsWith(".html") || p.equals("/"); }
  static String type(String p) {
    if (p.endsWith(".js")) return "text/javascript";
    if (p.endsWith(".css")) return "text/css";
    if (p.endsWith(".webp")) return "image/webp";
    if (p.endsWith(".woff2")) return "font/woff2";
    if (p.endsWith(".bin")) return "application/octet-stream";
    return "text/html";
  }

  @SuppressWarnings("deprecation") void cacheBarres() {
    getWindow().getDecorView().setSystemUiVisibility(View.SYSTEM_UI_FLAG_IMMERSIVE_STICKY | View.SYSTEM_UI_FLAG_HIDE_NAVIGATION | View.SYSTEM_UI_FLAG_FULLSCREEN
        | View.SYSTEM_UI_FLAG_LAYOUT_STABLE | View.SYSTEM_UI_FLAG_LAYOUT_HIDE_NAVIGATION | View.SYSTEM_UI_FLAG_LAYOUT_FULLSCREEN);
  }
  @Override public void onWindowFocusChanged(boolean f) { super.onWindowFocusChanged(f); if (f) cacheBarres(); }

  // retour : pause pendant la partie, sortie depuis le titre
  @SuppressWarnings("deprecation") @Override public void onBackPressed() {
    vue.evaluateJavascript("(function(){var J=self.JEU;if(!J||!J.enJeu)return 0;J.metPause(!J.pause);return 1})()", new ValueCallback<String>() {
      public void onReceiveValue(String r) { if (!"1".equals(r)) moveTaskToBack(true); }
    });
  }
  @Override protected void onPause() { super.onPause(); if (vue != null) vue.onPause(); }
  @Override protected void onResume() { super.onResume(); if (vue != null) vue.onResume(); }
  @Override protected void onDestroy() { if (vue != null) { vue.destroy(); vue = null; } super.onDestroy(); }
}
