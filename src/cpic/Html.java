package cpic;

import jakarta.servlet.http.HttpSession;

/** Output helpers used by the JSP pages. */
public final class Html {

    private Html() {}

    /** HTML-escapes any value; null becomes an empty string. */
    public static String h(Object value) {
        if (value == null) return "";
        String s = String.valueOf(value);
        StringBuilder sb = new StringBuilder(s.length() + 16);
        for (int i = 0; i < s.length(); i++) {
            char ch = s.charAt(i);
            switch (ch) {
                case '&' -> sb.append("&amp;");
                case '<' -> sb.append("&lt;");
                case '>' -> sb.append("&gt;");
                case '"' -> sb.append("&quot;");
                case '\'' -> sb.append("&#39;");
                default -> sb.append(ch);
            }
        }
        return sb.toString();
    }

    /** Escapes and shortens long values such as hashes and keys. */
    public static String shortH(Object value, int max) {
        if (value == null) return "";
        String s = String.valueOf(value);
        return s.length() <= max ? h(s) : h(s.substring(0, max)) + "&hellip;";
    }

    /** Escapes a value for use inside a URL query string. */
    public static String url(Object value) {
        return value == null ? "" : java.net.URLEncoder.encode(String.valueOf(value), java.nio.charset.StandardCharsets.UTF_8);
    }

    /** Hidden form field carrying the session's CSRF token. */
    public static String csrf(HttpSession session) {
        Object t = session == null ? null : session.getAttribute("csrf");
        return "<input type=\"hidden\" name=\"_csrf\" value=\"" + h(t) + "\">";
    }

    public static String param(jakarta.servlet.http.HttpServletRequest req, String name) {
        String v = req.getParameter(name);
        return v == null ? "" : v.strip();
    }

    public static boolean isPost(jakarta.servlet.http.HttpServletRequest req) {
        return "POST".equalsIgnoreCase(req.getMethod());
    }
}
