<%
    String pageTitle = "All Transactions";
    List<Map<String, Object>> rows = Db.query(
        "SELECT id, username, file_name, task, DATE_FORMAT(created_at, '%d/%m/%Y %H:%i:%s') AS dt "
      + "FROM transactions ORDER BY created_at DESC, id DESC");
%>
<%@ include file="/WEB-INF/jspf/top.jspf" %>

<% if (rows.isEmpty()) { %>
  <p class="card">No transactions yet.</p>
<% } else { %>
<div class="table-wrap">
<table>
  <thead><tr><th>ID</th><th>User</th><th>File name</th><th>Task</th><th>Date</th></tr></thead>
  <tbody>
  <% for (Map<String, Object> r : rows) { %>
    <tr><td><%= r.get("id") %></td><td><%= Html.h(r.get("username")) %></td><td><%= Html.h(r.get("file_name")) %></td>
        <td><%= Html.h(r.get("task")) %></td><td><%= Html.h(r.get("dt")) %></td></tr>
  <% } %>
  </tbody>
</table>
</div>
<% } %>

<%@ include file="/WEB-INF/jspf/bottom.jspf" %>
