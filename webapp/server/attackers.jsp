<%
    String pageTitle = "All Attackers";
    List<Map<String, Object>> rows = Db.query(
        "SELECT id, attacker, owner, file_name, type, DATE_FORMAT(created_at, '%d/%m/%Y %H:%i:%s') AS dt "
      + "FROM attacks ORDER BY created_at DESC, id DESC");
%>
<%@ include file="/WEB-INF/jspf/top.jspf" %>

<% if (rows.isEmpty()) { %>
  <p class="card">No attacks recorded.</p>
<% } else { %>
<div class="table-wrap">
<table>
  <thead><tr><th>ID</th><th>Attacker</th><th>File owner</th><th>File name</th><th>Type</th><th>Date</th></tr></thead>
  <tbody>
  <% for (Map<String, Object> r : rows) { %>
    <tr><td><%= r.get("id") %></td><td><%= Html.h(r.get("attacker")) %></td><td><%= Html.h(r.get("owner")) %></td>
        <td><%= Html.h(r.get("file_name")) %></td><td><span class="badge bad"><%= Html.h(r.get("type")) %></span></td>
        <td><%= Html.h(r.get("dt")) %></td></tr>
  <% } %>
  </tbody>
</table>
</div>
<% } %>

<%@ include file="/WEB-INF/jspf/bottom.jspf" %>
