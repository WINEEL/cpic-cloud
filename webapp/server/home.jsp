<%
    String pageTitle = "Cloud Server Dashboard";
    long files = Db.count("SELECT COUNT(*) FROM cloud_files");
    long tx = Db.count("SELECT COUNT(*) FROM transactions");
    long attacks = Db.count("SELECT COUNT(*) FROM attacks");
    long users = Db.count("SELECT COUNT(*) FROM users WHERE status = 'Authorized'");
%>
<%@ include file="/WEB-INF/jspf/top.jspf" %>

<div class="stats">
  <div class="stat"><span><%= files %></span>stored files</div>
  <div class="stat"><span><%= users %></span>active group users</div>
  <div class="stat"><span><%= tx %></span>transactions</div>
  <div class="stat"><span><%= attacks %></span>recorded attacks</div>
</div>

<div class="card">
  <p>The cloud server stores only encrypted files. It cannot read them: each group's files are encrypted
  with that group's key, which only approved members of the group can use.</p>
  <p>Use the menu to view files, transactions and attackers, and charts of download rank, attack rank,
  upload time delay and upload throughput.</p>
</div>

<%@ include file="/WEB-INF/jspf/bottom.jspf" %>
