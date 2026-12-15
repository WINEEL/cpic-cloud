<%
    String pageTitle = "Group Manager Dashboard";
    long waiting = Db.count("SELECT COUNT(*) FROM users WHERE status = 'Waiting'");
    long members = Db.count("SELECT COUNT(*) FROM users WHERE status = 'Authorized'");
    long files = Db.count("SELECT COUNT(*) FROM cloud_files");
    List<Map<String, Object>> groups = Db.query(
        "SELECT g.name, g.group_key, (SELECT COUNT(*) FROM users u WHERE u.group_id = g.id AND u.status = 'Authorized') AS members "
      + "FROM user_groups g ORDER BY g.name");
%>
<%@ include file="/WEB-INF/jspf/top.jspf" %>

<div class="stats">
  <div class="stat"><span><%= waiting %></span>users waiting for approval</div>
  <div class="stat"><span><%= members %></span>approved group members</div>
  <div class="stat"><span><%= files %></span>files in the cloud</div>
</div>

<% if (waiting > 0) { %>
  <p class="alert info"><%= waiting %> user(s) are waiting. <a href="<%= ctx %>/manager/users.jsp">Review them</a>.</p>
<% } %>

<div class="table-wrap">
<table>
  <thead><tr><th>Group</th><th>Members</th><th>Group key fingerprint</th></tr></thead>
  <tbody>
  <% for (Map<String, Object> g : groups) { %>
    <tr><td><%= Html.h(g.get("name")) %></td><td><%= g.get("members") %></td>
        <td class="mono"><%= Crypto.fingerprint((String) g.get("group_key")) %></td></tr>
  <% } %>
  </tbody>
</table>
</div>

<%@ include file="/WEB-INF/jspf/bottom.jspf" %>
