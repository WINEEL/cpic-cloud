<% String pageTitle = "Home"; %>
<%@ include file="/WEB-INF/jspf/top.jspf" %>

<section class="hero">
  <img src="<%= ctx %>/images/hero.svg" alt="Group members store signed, encrypted files in the cloud; a public verifier audits them">
</section>

<article class="card">
  <h2>Abstract</h2>
  <p class="keywords">Remote data checking &middot; cloud storage &middot; certificate-less signature &middot; data shared in a group</p>
  <p>Cloud storage gives people an efficient way to share data within a group. The cloud server is not
  trustworthy, so many Remote Data Possession Checking (RDPC) protocols have been proposed to ensure data
  integrity. Most RDPC protocols rely on a traditional Public Key Infrastructure (PKI), which has known
  security weaknesses and a heavy certificate-management burden. Identity-Based Cryptography (IBC) avoids
  certificates but suffers from key escrow. To solve both problems, this project uses the idea of
  certificate-less signatures to check the integrity of data shared among a group.</p>
</article>

<article class="card">
  <h2>Who does what</h2>
  <div class="roles">
    <a class="role" href="<%= ctx %>/user/home.jsp"><strong>Group User</strong>
      Registers, waits for approval, then encrypts and uploads files, searches and downloads group files, and checks the integrity of their own files.</a>
    <a class="role" href="<%= ctx %>/manager/home.jsp"><strong>Group Manager</strong>
      Approves registered users and issues them the group key that encrypts the group's shared data.</a>
    <a class="role" href="<%= ctx %>/verifier/home.jsp"><strong>Public Verifier</strong>
      Audits files in the cloud using only public information (the owner's public key and signature), without downloading the owner's data.</a>
    <a class="role" href="<%= ctx %>/server/home.jsp"><strong>Cloud Server</strong>
      Stores the encrypted files and monitors transactions, attacks, download ranks and upload performance.</a>
    <a class="role" href="<%= ctx %>/attacker/attack.jsp"><strong>Attacker (demo)</strong>
      Tampers with a file stored in the cloud, to show that the integrity check detects it.</a>
  </div>
</article>

<%@ include file="/WEB-INF/jspf/bottom.jspf" %>
