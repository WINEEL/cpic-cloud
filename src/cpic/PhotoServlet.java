package cpic;

import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.Map;

/** Serves a registered user's profile photo (Group Manager only, see web.xml). */
public class PhotoServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res) throws IOException {
        try {
            int id = Integer.parseInt(req.getParameter("id"));
            Map<String, Object> row = Db.one("SELECT photo, photo_type FROM users WHERE id = ?", id);
            if (row == null || row.get("photo") == null) {
                res.sendRedirect(req.getContextPath() + "/images/avatar.svg");
                return;
            }
            byte[] photo = (byte[]) row.get("photo");
            res.setContentType(String.valueOf(row.get("photo_type")));
            res.setHeader("X-Content-Type-Options", "nosniff");
            res.setContentLength(photo.length);
            res.getOutputStream().write(photo);
        } catch (NumberFormatException e) {
            res.sendError(HttpServletResponse.SC_BAD_REQUEST);
        } catch (Exception e) {
            throw new IOException(e);
        }
    }
}
