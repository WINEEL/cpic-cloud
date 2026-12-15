<%
    String pageTitle = "Public Verifier Dashboard";
    long pending = Db.count("SELECT COUNT(*) FROM cloud_files WHERE status = 'Not Verified'");
    long verified = Db.count("SELECT COUNT(*) FROM cloud_files WHERE status = 'Verified'");
    long failed = Db.count("SELECT COUNT(*) FROM verifier_logs WHERE result = 'Failed'");
%>
<%@ include file="/WEB-INF/jspf/top.jspf" %>

<div class="stats">
  <div class="stat"><span><%= pending %></span>files waiting for audit</div>
  <div class="stat"><span><%= verified %></span>files verified</div>
  <div class="stat"><span><%= failed %></span>attacked files removed</div>
</div>

<div class="card">
  <h2>How the audit works</h2>
  <p>The verifier never needs the owner's data or secret keys. For each file it recomputes the SHA-256 hash of
  the encrypted copy stored in the cloud and checks it against the owner's Ed25519 signature, using only the
  owner's <strong>public</strong> key. A valid signature means the cloud still holds exactly what the owner uploaded.
  If the check fails, the file was attacked: it is deleted and the owner is told to upload it again.</p>
  <p><a href="<%= ctx %>/verifier/verify.jsp">Audit cloud files &rarr;</a></p>
</div>

<%@ include file="/WEB-INF/jspf/bottom.jspf" %>
