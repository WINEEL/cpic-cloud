<%@ include file="/WEB-INF/jspf/user.jspf" %>
<%
    String pageTitle = "Group User Dashboard";
    long myFiles = Db.count("SELECT COUNT(*) FROM cloud_files WHERE owner = ?", myName);
    long verified = Db.count("SELECT COUNT(*) FROM cloud_files WHERE owner = ? AND status = 'Verified'", myName);
    long groupFiles = Db.count("SELECT COUNT(*) FROM cloud_files WHERE group_id = ? AND owner <> ?", myGroup, myName);
%>
<%@ include file="/WEB-INF/jspf/top.jspf" %>

<div class="card">
  <p>Welcome, <strong><%= Html.h(myName) %></strong>.</p>
  <dl class="facts">
    <dt>Group</dt><dd><%= Html.h(me.get("group_name")) %></dd>
    <dt>Group key fingerprint</dt><dd><code><%= Crypto.fingerprint(groupKey) %></code></dd>
    <dt>Signing key fingerprint</dt>
    <dd><% if (me.get("public_key") != null) { %><code><%= Crypto.fingerprint((String) me.get("public_key")) %></code><% } else { %><span class="muted">created on your first upload</span><% } %></dd>
  </dl>
</div>

<div class="stats">
  <div class="stat"><span><%= myFiles %></span>my files in the cloud</div>
  <div class="stat"><span><%= verified %></span>verified by the public verifier</div>
  <div class="stat"><span><%= groupFiles %></span>files shared by my group</div>
</div>

<div class="card">
  <h2>What you can do</h2>
  <ol class="steps">
    <li><a href="<%= ctx %>/user/upload.jsp">Upload a file</a>: it is encrypted with your group key, hashed and signed before it goes to the cloud.</li>
    <li>Wait for the <strong>public verifier</strong> to audit it.</li>
    <li><a href="<%= ctx %>/user/verify.jsp">Verify your file</a> at any time; if it was tampered with, it is restored from your own copy.</li>
    <li><a href="<%= ctx %>/user/search.jsp">Search</a> and <a href="<%= ctx %>/user/download.jsp">download</a> files shared by your group.</li>
  </ol>
</div>

<%@ include file="/WEB-INF/jspf/bottom.jspf" %>
