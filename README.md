# CPIC: Certificate-less Public Integrity Checking of Group Shared Data on Cloud Storage

A web application in which members of a group share encrypted files through an untrusted cloud
server, and a **public verifier** checks that the stored files have not been tampered with, using
only public information.

This was our **B.Tech (Computer Science & Engineering) mini project** for the 7th semester (2022&ndash;23) at
**QIS College of Engineering & Technology (Autonomous)**. In 2026 it was brought up to date: same
technology stack (Java, JSP, Tomcat, MySQL) on current versions, real cryptography, and current security practices.

![Home page](docs/screenshots/home.png)

## Team

| Name | Role |
|---|---|
| Motumarri Lakshmi Chandana | Team member |
| Dasari Wineel Wilson | Team member |
| Kollipara Naga Likhitha | Team member |
| Arudra Vineela | Team member |
| Sk. Mahaboob Basha, Associate Professor, Dept. of CSE | Project guide |

## Publication

Our work on this project was published as:

> Sk Mahaboob Basha, Motumarri Lakshmi Chandana, Dasari Wineel Wilson, Kollipara Naga Likhitha, Arudra Vineela,
> **"Independent Fidelity Verification of Party Distributed Information Stored on Cloud Computing Without a Certification"**,
> *Journal of Engineering Sciences (JES)*, Vol. 13, Issue 12, 2023, pp. 850&ndash;858.
> DOI: 10.15433/JES.2023.V13I12.43P.100

(The journal's website, jespublication.com, is no longer online.)

### Base paper

The project implements the idea of:

> Jiguo Li, Hao Yan, Yichen Zhang, **"Certificateless Public Integrity Checking of Group Shared Data on Cloud Storage"**,
> *IEEE Transactions on Services Computing*. DOI: [10.1109/TSC.2018.2789893](https://doi.org/10.1109/TSC.2018.2789893)

## Roles

| Role | What they do |
|---|---|
| **Group User** | Registers and waits for approval. Then encrypts and uploads files, searches and downloads files shared by the group, and verifies their own files (restoring a tampered cloud copy from their own copy). |
| **Group Manager** | Approves or revokes users, which grants or removes access to the group key. |
| **Public Verifier** | Audits files in the cloud using only the owner's public key and signature. A file that fails the audit is removed and the owner is notified. |
| **Cloud Server** | Stores the encrypted files. Views all files, transactions and attackers, plus charts of download rank, attack rank, upload time delay and throughput. |
| **Attacker** (demo) | Modifies a stored file, so that you can watch the integrity checks catch it. |

## How it works

| Step | Mechanism |
|---|---|
| Group key | Each group has a random **AES-256** key. Only approved members can use it. |
| Upload | Content is encrypted with **AES-256-GCM**. The SHA-256 hash of the ciphertext is the file's integrity tag, and the owner signs the tag with **Ed25519**. The cloud copy and the owner's copy are both stored. |
| Deduplication | Identical content already stored in the same group is not uploaded twice. |
| Public audit | The verifier re-hashes the cloud copy and checks the owner's signature with the owner's **public** key. It never sees the data or any secret key. |
| Owner check | The owner compares the cloud copy against their signature and their own copy, and restores the cloud copy if it was attacked. |
| Download | Needs the file's secret key. Wrong keys are recorded as attacks, and a tampered file fails GCM authentication instead of returning corrupted data. |
| Passwords | Salted **PBKDF2-HMAC-SHA256** (210,000 iterations). |

> **Note on "certificate-less".** The base paper uses a pairing-based certificate-less signature
> scheme. This implementation uses standard JDK cryptography (Ed25519) to show the same protocol flow:
> sign on upload, audit publicly, detect and recover from tampering. It is not an implementation of the
> paper's pairing scheme. To keep the demo simple, users' signing keys are also stored on the server.
> This is a teaching project, not production software.

## Screenshots

| Group user: my files | Group manager: approvals |
|---|---|
| ![My files](docs/screenshots/user-files.png) | ![Users and approval](docs/screenshots/manager-users.png) |
| **Public verifier: audit log** | **Cloud server: attackers** |
| ![Audit log](docs/screenshots/verifier-log.png) | ![Attackers](docs/screenshots/server-attackers.png) |

## Tech stack

| | Original (2022) | Now |
|---|---|---|
| Language / runtime | Java 6&ndash;8 | **Java 25 LTS** (21+ works) |
| Web | JSP on Tomcat 6 (`javax.servlet`) | JSP on **Tomcat 11** (`jakarta.servlet`, Servlet 6.1) |
| Database | MySQL 5.x, Connector/J 5.1.5 | **MySQL 8.4 LTS**, Connector/J 26.10 |
| Libraries | 10 jars (Bouncy Castle, COS upload, JS Charts, jQuery 1.4, Cufón...) | **only the MySQL driver**; everything else uses the JDK, Servlet API and plain CSS/JS |

## Getting started (macOS with Homebrew)

```bash
# 1. Install Java 25, Tomcat 11 and MySQL 8.4
brew install openjdk@25 tomcat mysql@8.4
brew services start mysql@8.4

# 2. Create the database, its user and the demo accounts (drops any existing 'cpic' database)
scripts/setup-db.sh

# 3. Build and run (downloads the MySQL driver on first run and verifies its checksum)
scripts/run.sh            # foreground, Ctrl+C to stop
# or: scripts/run.sh start / scripts/run.sh stop
```

Open **http://localhost:8080/cpic/**

On Linux or Windows, install JDK 21+, Tomcat 11 and MySQL 8.4 yourself, then set `JAVA_HOME` and
`CATALINA_HOME` before running `scripts/run.sh` (on Windows, use WSL or Git Bash). If your MySQL root
user has a password, use `scripts/setup-db.sh -p`.

### Demo accounts

| Role | Username | Password |
|---|---|---|
| Cloud Server | `cloud` | `cloud123` |
| Public Verifier | `verifier` | `verifier123` |
| Group Manager | `manager` | `manager123` |
| Group User (Software Developer) | `alice` | `alice123` |
| Group User (Software Developer) | `bob` | `bob123` |
| Group User (Auditor, waiting for approval) | `charlie` | `charlie123` |

### A 5-minute demo

1. Log in as **alice** and upload a file from [`samples/`](samples/).
2. Log in as **verifier** and click *Verify*. The file becomes *Verified*.
3. Log in as **bob** (same group). *Search* for a word in alice's file, then *Download* it.
4. Open **Attacker**, find alice's file and change its stored content.
5. As **bob**, try to download it again: it fails the integrity check.
6. As **alice**, open *Verify My File*: the attack is detected and the file is restored.
7. Attack it again, then audit it as **verifier**: the file fails the audit and is removed.
8. As **cloud**, look at *All Attackers* and the charts.
9. As **manager**, approve **charlie**, who can then log in.

## Configuration

The app reads its database connection from environment variables:

| Variable | Default |
|---|---|
| `CPIC_DB_URL` | `jdbc:mysql://localhost:3306/cpic?...` |
| `CPIC_DB_USER` | `cpic` |
| `CPIC_DB_PASSWORD` | `cpic` |

Change the `cpic` user's password (in `database/schema.sql`) and set `CPIC_DB_PASSWORD` for anything other than local use.

## Project structure

```
src/cpic/            Java helpers: database access, crypto, login filter, photo servlet
webapp/              The web application (JSP pages, CSS, JS, images, WEB-INF/web.xml)
  user/ manager/ verifier/ server/   pages for each role (protected by AuthFilter)
  attacker/          the attack simulation (public)
  WEB-INF/jspf/      shared page layout
database/            schema.sql and seed.sql (demo data)
samples/             text files to upload
scripts/             setup-db.sh and run.sh
```

## History

The original 2022 code was built on an existing base project and adapted for our mini project.
The 2026 update rewrote it while keeping the same features and roles:

- Upgraded to Java 25, Tomcat 11 (Jakarta EE) and MySQL 8.4, and removed every third-party library except the MySQL driver.
- Replaced placeholder cryptography (Base64 shown as "encryption", fake RSA keys) with AES-256-GCM, SHA-256 and Ed25519.
- Fixed SQL injection (prepared statements everywhere), plain-text passwords, missing access control,
  login state shared between all visitors, cross-site scripting and cross-site request forgery.
- Fixed broken links, dead pages, Windows-only file paths and crashes in registration and upload.
- Organized pages by role, with a shared layout and a new self-made stylesheet and graphics.
- Replaced all sample data with fictional accounts and original sample texts.

## License

[MIT](LICENSE)
