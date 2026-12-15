<%
    Map<String, String> roles = new LinkedHashMap<>();
    roles.put("server", "Cloud Server");
    roles.put("verifier", "Public Verifier");
    roles.put("user", "Group User");
    roles.put("manager", "Group Manager");

    String role = Html.param(request, "role");
    if (!roles.containsKey(role)) role = "user";
    request.setAttribute("nav", role);

    String error = null;
    String username = Html.param(request, "username");

    if (Html.isPost(request)) {
        String password = request.getParameter("password");
        Map<String, Object> row;
        if (role.equals("user")) {
            row = Db.one("SELECT id, username, password_hash, status, group_id FROM users WHERE username = ?", username);
        } else {
            row = Db.one("SELECT id, username, password_hash FROM staff WHERE role = ? AND username = ?", role, username);
        }
        boolean ok = Crypto.checkPassword(password, row == null ? Crypto.DUMMY_HASH : (String) row.get("password_hash")) && row != null;

        if (!ok) {
            error = "Invalid username or password.";
        } else if (role.equals("user") && !"Authorized".equals(row.get("status"))) {
            error = "Your account is waiting for approval by the Group Manager.";
        } else {
            session.invalidate();                       // new session id on login
            jakarta.servlet.http.HttpSession s = request.getSession(true);
            s.setAttribute("role", role);
            s.setAttribute("username", row.get("username"));
            s.setAttribute("userId", row.get("id"));
            s.setAttribute("csrf", Crypto.token(16));
            if (role.equals("user")) s.setAttribute("groupId", row.get("group_id"));
            response.sendRedirect(request.getContextPath() + "/" + role + "/home.jsp");
            return;
        }
    }
    String pageTitle = roles.get(role) + " Login";
%>
<%@ include file="/WEB-INF/jspf/top.jspf" %>

<div class="card narrow">
  <% if (error != null) { %><p class="alert error"><%= Html.h(error) %></p><% } %>
  <form method="post" action="<%= ctx %>/login.jsp" class="form">
    <input type="hidden" name="role" value="<%= Html.h(role) %>">
    <label>Username <input name="username" value="<%= Html.h(username) %>" required autofocus autocomplete="username"></label>
    <label>Password <input name="password" type="password" required autocomplete="current-password"></label>
    <div class="actions"><button type="submit">Log in</button></div>
  </form>
  <% if (role.equals("user")) { %>
    <p class="muted">New user? <a href="<%= ctx %>/register.jsp">Register here</a>. Your account must be approved by the Group Manager before you can log in.</p>
  <% } %>
</div>

<%@ include file="/WEB-INF/jspf/bottom.jspf" %>
