<%
    String pageTitle = "Users & Approval";
    String message = null;
    if (Html.isPost(request)) {
        String action = Html.param(request, "action");
        int id = Integer.parseInt(Html.param(request, "id"));
        if (action.equals("approve")) {
            // Approving a user gives them access to the group key and creates their signing key pair.
            Map<String, Object> u = Db.one("SELECT username, public_key FROM users WHERE id = ?", id);
            if (u != null) {
                if (u.get("public_key") == null) {
                    String[] keys = Crypto.newSigningKeys();
                    Db.update("UPDATE users SET public_key = ?, private_key = ? WHERE id = ?", keys[0], keys[1], id);
                }
                Db.update("UPDATE users SET status = 'Authorized' WHERE id = ?", id);
                message = "Approved " + u.get("username") + " and issued the group key.";
            }
        } else if (action.equals("revoke")) {
            Db.update("UPDATE users SET status = 'Waiting' WHERE id = ?", id);
            message = "Access revoked. The user can no longer log in or read group files.";
        }
    }
    List<Map<String, Object>> users = Db.query(
        "SELECT u.id, u.username, u.email, u.status, u.public_key, g.name AS group_name, g.group_key "
      + "FROM users u JOIN user_groups g ON g.id = u.group_id ORDER BY u.status DESC, u.id");
%>
<%@ include file="/WEB-INF/jspf/top.jspf" %>

<% if (message != null) { %><p class="alert ok"><%= Html.h(message) %></p><% } %>

<div class="table-wrap">
<table>
  <thead><tr><th>Photo</th><th>User name</th><th>Email</th><th>Group</th><th>Status</th><th>Group key</th><th></th></tr></thead>
  <tbody>
  <% for (Map<String, Object> u : users) { boolean ok = "Authorized".equals(u.get("status")); %>
    <tr>
      <td><img class="avatar" src="<%= ctx %>/manager/photo?id=<%= u.get("id") %>" alt="" width="48" height="48"></td>
      <td><%= Html.h(u.get("username")) %></td>
      <td><%= Html.h(u.get("email")) %></td>
      <td><%= Html.h(u.get("group_name")) %></td>
      <td><span class="badge <%= ok ? "ok" : "wait" %>"><%= Html.h(u.get("status")) %></span></td>
      <td class="mono nowrap"><%= ok ? Crypto.fingerprint((String) u.get("group_key")) : "Not assigned" %></td>
      <td>
        <form method="post">
          <%= Html.csrf(session) %>
          <input type="hidden" name="id" value="<%= u.get("id") %>">
          <% if (ok) { %>
            <button name="action" value="revoke" class="secondary small" data-confirm="Revoke this user's access?">Revoke</button>
          <% } else { %>
            <button name="action" value="approve" class="small">Approve &amp; issue key</button>
          <% } %>
        </form>
      </td>
    </tr>
  <% } %>
  </tbody>
</table>
</div>

<%@ include file="/WEB-INF/jspf/bottom.jspf" %>
