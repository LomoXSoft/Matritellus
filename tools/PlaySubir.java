// Uploads Matritellus to Google Play through the Play Developer API, with the service account the user made for it
// (PublicarGooglePlay, 11 Dec 2026). Only the JDK: run it with the JDK beside bundletool, no libraries to download.
//
//   java tools/PlaySubir.java estado                                  the releases in every track (reads only)
//   java tools/PlaySubir.java paises                                  the countries of each track (reads only)
//   java tools/PlaySubir.java subir <aab> <track> <notes.txt>         uploads the bundle and releases it on <track>
//   java tools/PlaySubir.java publicar <versionCode> <track> <notes.txt>   an uploaded versionCode to <track> (promote)
//
// <track>: internal (prueba interna), alpha (prueba cerrada «Alpha») or beta (prueba abierta: ANYONE can join, only on
// the user's word; first asked for with 0.7.0, 28 Dec 2026). Production is refused in
// these two on purpose; it has its own: ensayo-produccion <versionCode> <notes.txt> (a rehearsal, changes nothing) and
// a-produccion <versionCode> <notes.txt> PUBLICAR-A-TODO-EL-MUNDO, only on the user's word.
// The notes file is plain text in UTF-8, the es-ES release notes (500 characters at most).
// The key: C:\Users\luis_\Fable\tools\play-api.json, or the path in PLAY_API_KEY. It is secret: this program
// never prints it nor the access token, and it lives outside the repository.

import java.net.URI;
import java.net.URLEncoder;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.security.KeyFactory;
import java.security.PrivateKey;
import java.security.Signature;
import java.security.spec.PKCS8EncodedKeySpec;
import java.time.Duration;
import java.util.ArrayList;
import java.util.Base64;
import java.util.List;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

public class PlaySubir {
    static final String PKG = "com.lomoxgames.matritellus";
    static final String API = "https://androidpublisher.googleapis.com/androidpublisher/v3/applications/" + PKG;
    static final String UPLOAD = "https://androidpublisher.googleapis.com/upload/androidpublisher/v3/applications/" + PKG;
    static final String KEY_DEFAULT = "C:\\Users\\luis_\\Fable\\tools\\play-api.json";
    static final List<String> TRACKS = List.of("internal", "alpha", "beta");
    static final HttpClient HTTP = HttpClient.newBuilder().connectTimeout(Duration.ofSeconds(30)).build();
    static String token;

    public static void main(String[] args) throws Exception {
        System.setOut(new java.io.PrintStream(new java.io.FileOutputStream(java.io.FileDescriptor.out), true, StandardCharsets.UTF_8));
        if (args.length == 0) {
            usage();
            return;
        }
        token = accessToken();
        switch (args[0]) {
            case "estado" -> estado();
            case "paises" -> paises();
            case "subir" -> {
                if (args.length != 4) { usage(); return; }
                release(Path.of(args[1]), null, track(args[2]), notes(args[3]));
            }
            case "publicar" -> {
                if (args.length != 4) { usage(); return; }
                release(null, args[1], track(args[2]), notes(args[3]));
            }
            // (production has its own words, so that no other command can reach it by mistake)
            case "ensayo-produccion" -> {
                if (args.length != 3) { usage(); return; }
                production(args[1], notes(args[2]), false);
            }
            case "a-produccion" -> {
                if (args.length != 4 || !args[3].equals("PUBLICAR-A-TODO-EL-MUNDO")) { usage(); return; }
                production(args[1], notes(args[2]), true);
            }
            default -> usage();
        }
    }

    static void usage() {
        System.out.println("java tools/PlaySubir.java estado | paises | subir <aab> <internal|alpha|beta> <notes.txt> | publicar <versionCode> <internal|alpha|beta> <notes.txt>");
    }

    static String track(String t) {
        if (!TRACKS.contains(t)) throw new IllegalArgumentException("track must be internal, alpha or beta, not " + t);
        return t;
    }

    static String notes(String file) throws Exception {
        String s = Files.readString(Path.of(file), StandardCharsets.UTF_8).strip();
        if (s.length() > 500) throw new IllegalArgumentException("the notes are " + s.length() + " characters (500 at most)");
        return s;
    }

    // ---- what is in each track, without changing anything (the edit is thrown away)
    static void estado() throws Exception {
        String edit = field(call("POST", API + "/edits", "{}"), "id");
        try {
            String body = call("GET", API + "/edits/" + edit + "/tracks", null);
            Matcher m = Pattern.compile("\"track\"\\s*:\\s*\"([^\"]+)\"").matcher(body);
            List<Integer> starts = new ArrayList<>();
            List<String> names = new ArrayList<>();
            while (m.find()) { starts.add(m.start()); names.add(m.group(1)); }
            for (int i = 0; i < names.size(); i++) {
                String part = body.substring(starts.get(i), i + 1 < starts.size() ? starts.get(i + 1) : body.length());
                StringBuilder sb = new StringBuilder(names.get(i) + ":");
                // (each release has one versionCodes and one status, with its notes in between: paired in order)
                List<String> codes = new ArrayList<>();
                List<String> states = new ArrayList<>();
                Matcher c = Pattern.compile("\"versionCodes\"\\s*:\\s*\\[([^\\]]*)\\]").matcher(part);
                while (c.find()) codes.add(c.group(1).replaceAll("[\"\\s]", ""));
                Matcher s = Pattern.compile("\"status\"\\s*:\\s*\"([^\"]+)\"").matcher(part);
                while (s.find()) states.add(s.group(1));
                for (int k = 0; k < codes.size(); k++)
                    sb.append(" ").append(codes.get(k)).append(" (").append(k < states.size() ? states.get(k) : "?").append(")");
                if (codes.isEmpty()) sb.append(" (nothing)");
                System.out.println(sb);
            }
        } finally {
            call("DELETE", API + "/edits/" + edit, null);
        }
    }

    // ---- the countries each track reaches (reads only)
    static void paises() throws Exception {
        String edit = field(call("POST", API + "/edits", "{}"), "id");
        try {
            for (String t : List.of("alpha", "beta", "production")) {
                try {
                    String b = call("GET", API + "/edits/" + edit + "/countryAvailability/" + t, null);
                    Matcher c = Pattern.compile("\"countryCode\"\\s*:\\s*\"([A-Z]+)\"").matcher(b);
                    List<String> l = new ArrayList<>();
                    while (c.find()) l.add(c.group(1));
                    System.out.println(t + ": " + l.size() + " countries " + (l.size() > 12 ? l.subList(0, 12) + "..." : l) + (b.contains("\"restOfWorld\": true") || b.contains("\"restOfWorld\":true") ? " + rest of world" : "")
                            + (b.contains("syncWithProduction\": true") || b.contains("syncWithProduction\":true") ? " (as production)" : ""));
                } catch (Exception e) { System.out.println(t + ": " + e.getMessage()); }
            }
        } finally {
            call("DELETE", API + "/edits/" + edit, null);
        }
    }

    // ---- an uploaded versionCode to production. send=false: Google checks it (edits:validate) and the edit is thrown away
    static void production(String code, String notesText, boolean send) throws Exception {
        String edit = field(call("POST", API + "/edits", "{}"), "id");
        boolean done = false;
        try {
            call("PUT", API + "/edits/" + edit + "/tracks/production", "{\"track\":\"production\",\"releases\":[{\"versionCodes\":[\"" + code
                    + "\"],\"status\":\"completed\",\"releaseNotes\":[{\"language\":\"es-ES\",\"text\":" + json(notesText) + "}]}]}");
            call("POST", API + "/edits/" + edit + ":validate", "");
            System.out.println("Google accepts versionCode " + code + " on production");
            if (send) {
                call("POST", API + "/edits/" + edit + ":commit", "");
                done = true;
                System.out.println("SENT to production: versionCode " + code + " (Google reviews it before it shows)");
            }
        } finally {
            if (!done) {
                try { call("DELETE", API + "/edits/" + edit, null); } catch (Exception ignored) { }
                System.out.println("nothing was changed on Play (the edit was thrown away)");
            }
        }
    }

    // ---- a release on a track: the bundle uploaded first (subir), or a versionCode already on Play (publicar)
    static void release(Path aab, String code, String track, String notesText) throws Exception {
        String edit = field(call("POST", API + "/edits", "{}"), "id");
        boolean done = false;
        try {
            if (aab != null) {
                long mb = Files.size(aab) / (1024 * 1024);
                System.out.println("uploading " + aab + " (" + mb + " MB)...");
                long t0 = System.currentTimeMillis();
                HttpRequest req = HttpRequest.newBuilder(URI.create(UPLOAD + "/edits/" + edit + "/bundles?uploadType=media&ackBundleInstallationWarning=true"))
                        .timeout(Duration.ofMinutes(90))
                        .header("Authorization", "Bearer " + token)
                        .header("Content-Type", "application/octet-stream")
                        .POST(HttpRequest.BodyPublishers.ofFile(aab)).build();
                HttpResponse<String> res = HTTP.send(req, HttpResponse.BodyHandlers.ofString());
                check(res, "bundle upload");
                code = field(res.body(), "versionCode");
                System.out.println("uploaded in " + (System.currentTimeMillis() - t0) / 1000 + " s: versionCode " + code);
            }
            String body = "{\"track\":\"" + track + "\",\"releases\":[{\"versionCodes\":[\"" + code + "\"],\"status\":\"completed\","
                    + "\"releaseNotes\":[{\"language\":\"es-ES\",\"text\":" + json(notesText) + "}]}]}";
            call("PUT", API + "/edits/" + edit + "/tracks/" + track, body);
            String commit = call("POST", API + "/edits/" + edit + ":commit", "");
            done = true;
            System.out.println("released versionCode " + code + " on " + track + " (edit " + field(commit, "id") + " committed)");
        } finally {
            if (!done) {
                try { call("DELETE", API + "/edits/" + edit, null); } catch (Exception ignored) { }
                System.out.println("nothing was changed on Play (the edit was thrown away)");
            }
        }
    }

    // ---- OAuth: a JWT signed with the service account's key, swapped for an access token
    static String accessToken() throws Exception {
        String keyPath = System.getenv().getOrDefault("PLAY_API_KEY", KEY_DEFAULT);
        String key = Files.readString(Path.of(keyPath), StandardCharsets.UTF_8);
        String email = field(key, "client_email");
        String tokenUri = field(key, "token_uri");
        String pem = field(key, "private_key").replace("-----BEGIN PRIVATE KEY-----", "").replace("-----END PRIVATE KEY-----", "").replaceAll("\\s", "");
        PrivateKey pk = KeyFactory.getInstance("RSA").generatePrivate(new PKCS8EncodedKeySpec(Base64.getDecoder().decode(pem)));
        long now = System.currentTimeMillis() / 1000;
        Base64.Encoder b64 = Base64.getUrlEncoder().withoutPadding();
        String head = b64.encodeToString("{\"alg\":\"RS256\",\"typ\":\"JWT\"}".getBytes(StandardCharsets.UTF_8));
        String claims = b64.encodeToString(("{\"iss\":" + json(email) + ",\"scope\":\"https://www.googleapis.com/auth/androidpublisher\",\"aud\":"
                + json(tokenUri) + ",\"iat\":" + now + ",\"exp\":" + (now + 3600) + "}").getBytes(StandardCharsets.UTF_8));
        Signature sig = Signature.getInstance("SHA256withRSA");
        sig.initSign(pk);
        sig.update((head + "." + claims).getBytes(StandardCharsets.UTF_8));
        String jwt = head + "." + claims + "." + b64.encodeToString(sig.sign());
        String form = "grant_type=" + URLEncoder.encode("urn:ietf:params:oauth:grant-type:jwt-bearer", StandardCharsets.UTF_8) + "&assertion=" + jwt;
        HttpRequest req = HttpRequest.newBuilder(URI.create(tokenUri)).timeout(Duration.ofSeconds(60))
                .header("Content-Type", "application/x-www-form-urlencoded").POST(HttpRequest.BodyPublishers.ofString(form)).build();
        HttpResponse<String> res = HTTP.send(req, HttpResponse.BodyHandlers.ofString());
        if (res.statusCode() != 200) throw new RuntimeException("sign-in refused (" + res.statusCode() + "): " + error(res.body()));
        System.out.println("signed in as " + email);
        return field(res.body(), "access_token");
    }

    static String call(String method, String url, String body) throws Exception {
        HttpRequest.Builder b = HttpRequest.newBuilder(URI.create(url)).timeout(Duration.ofMinutes(5)).header("Authorization", "Bearer " + token);
        if (body != null) {
            b.header("Content-Type", "application/json; charset=utf-8").method(method, HttpRequest.BodyPublishers.ofString(body, StandardCharsets.UTF_8));
        } else {
            b.method(method, HttpRequest.BodyPublishers.noBody());
        }
        HttpResponse<String> res = HTTP.send(b.build(), HttpResponse.BodyHandlers.ofString(StandardCharsets.UTF_8));
        check(res, method + " " + url.replace(API, ""));
        return res.body();
    }

    static void check(HttpResponse<String> res, String what) {
        if (res.statusCode() / 100 != 2) throw new RuntimeException(what + " failed (" + res.statusCode() + "): " + error(res.body()));
    }

    static String error(String body) {
        try { return field(body, "message"); } catch (Exception e) { return body.length() > 400 ? body.substring(0, 400) : body; }
    }

    // a field of a JSON text, string or number (the first one with that name)
    static String field(String text, String name) {
        Matcher m = Pattern.compile("\"" + Pattern.quote(name) + "\"\\s*:\\s*(\"([^\"\\\\]*+(?:\\\\.[^\"\\\\]*+)*+)\"|(-?\\d+))").matcher(text);
        if (!m.find()) throw new RuntimeException("no \"" + name + "\" in the answer");
        if (m.group(3) != null) return m.group(3);
        return m.group(2).replace("\\n", "\n").replace("\\/", "/").replace("\\\"", "\"").replace("\\\\", "\\");
    }

    static String json(String s) {
        StringBuilder sb = new StringBuilder("\"");
        for (char c : s.toCharArray()) {
            switch (c) {
                case '"' -> sb.append("\\\"");
                case '\\' -> sb.append("\\\\");
                case '\n' -> sb.append("\\n");
                case '\r' -> { }
                case '\t' -> sb.append("\\t");
                default -> { if (c < 0x20) sb.append(String.format("\\u%04x", (int) c)); else sb.append(c); }
            }
        }
        return sb.append("\"").toString();
    }
}
