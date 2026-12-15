<%@ include file="/WEB-INF/jspf/user.jspf" %>
<%
    String pageTitle = "Search Group Files";
    String keyword = Html.param(request, "keyword");
    List<Map<String, Object>> hits = new ArrayList<>();
    if (!keyword.isEmpty()) {
        String k = keyword.toLowerCase();
        for (Map<String, Object> f : Db.query(
                "SELECT owner, file_name, ciphertext FROM cloud_files WHERE group_id = ? AND owner <> ? ORDER BY file_name", myGroup, myName)) {
            String name = (String) f.get("file_name");
            String text = null;
            try {
                text = Crypto.decrypt((String) f.get("ciphertext"), groupKey);
            } catch (java.security.GeneralSecurityException tampered) {
                f.put("tampered", true);
            }
            if (name.toLowerCase().contains(k) || (text != null && text.toLowerCase().contains(k))) hits.add(f);
        }
    }
%>
<%@ include file="/WEB-INF/jspf/top.jspf" %>

<div class="card">
  <form method="get" class="form inline">
    <label>Keyword <input name="keyword" value="<%= Html.h(keyword) %>" required></label>
    <button type="submit">Search</button>
  </form>
  <p class="muted">Searches the names and the decrypted content of files shared by other members of your group.</p>
</div>

<% if (!keyword.isEmpty()) { %>
  <% if (hits.isEmpty()) { %>
    <p class="card">No files match &quot;<%= Html.h(keyword) %>&quot;.</p>
  <% } else { %>
  <div class="table-wrap">
  <table>
    <thead><tr><th>File name</th><th>Owner</th><th></th></tr></thead>
    <tbody>
    <% for (Map<String, Object> f : hits) { %>
      <tr>
        <td><%= Html.h(f.get("file_name")) %>
          <% if (f.containsKey("tampered")) { %><span class="badge bad">integrity failure</span><% } %></td>
        <td><%= Html.h(f.get("owner")) %></td>
        <td><a href="<%= ctx %>/user/download.jsp?fileName=<%= Html.url(f.get("file_name")) %>&amp;owner=<%= Html.url(f.get("owner")) %>">Download</a></td>
      </tr>
    <% } %>
    </tbody>
  </table>
  </div>
  <% } %>
<% } %>

<%@ include file="/WEB-INF/jspf/bottom.jspf" %>
