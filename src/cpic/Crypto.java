package cpic;

import java.nio.ByteBuffer;
import java.nio.charset.StandardCharsets;
import java.security.GeneralSecurityException;
import java.security.KeyFactory;
import java.security.KeyPair;
import java.security.KeyPairGenerator;
import java.security.MessageDigest;
import java.security.SecureRandom;
import java.security.Signature;
import java.security.spec.PKCS8EncodedKeySpec;
import java.security.spec.X509EncodedKeySpec;
import java.util.Base64;
import java.util.HexFormat;
import javax.crypto.Cipher;
import javax.crypto.SecretKeyFactory;
import javax.crypto.spec.GCMParameterSpec;
import javax.crypto.spec.PBEKeySpec;
import javax.crypto.spec.SecretKeySpec;

/**
 * All cryptography used by the application, built only on the JDK.
 *
 * <ul>
 *   <li>File content is encrypted with AES-256-GCM using the group's shared key.</li>
 *   <li>The integrity tag of a stored file is SHA-256 over its ciphertext.</li>
 *   <li>The owner signs the tag with Ed25519, so anyone holding the owner's public
 *       key (the public verifier) can audit the cloud copy without the owner's data.</li>
 *   <li>Passwords are stored as salted PBKDF2-HMAC-SHA256 hashes.</li>
 * </ul>
 */
public final class Crypto {

    private static final SecureRandom RANDOM = new SecureRandom();
    private static final Base64.Encoder B64 = Base64.getEncoder();
    private static final Base64.Decoder B64D = Base64.getDecoder();
    private static final HexFormat HEX = HexFormat.of();

    private static final int GCM_IV_BYTES = 12;
    private static final int GCM_TAG_BITS = 128;
    private static final int PBKDF2_ITERATIONS = 210_000;

    /** Used to keep login timing the same whether or not a username exists. */
    public static final String DUMMY_HASH = hashPassword("not-a-real-password");

    private Crypto() {}

    // ---- random values ---------------------------------------------------------

    public static byte[] randomBytes(int n) {
        byte[] b = new byte[n];
        RANDOM.nextBytes(b);
        return b;
    }

    /** Random hex token, e.g. for CSRF tokens and per-file access keys. */
    public static String token(int bytes) {
        return HEX.formatHex(randomBytes(bytes));
    }

    /** A fresh AES-256 key, Base64 encoded. */
    public static String newGroupKey() {
        return B64.encodeToString(randomBytes(32));
    }

    // ---- hashing ---------------------------------------------------------------

    public static String sha256Hex(String text) {
        return sha256Hex(text.getBytes(StandardCharsets.UTF_8));
    }

    public static String sha256Hex(byte[] data) {
        try {
            return HEX.formatHex(MessageDigest.getInstance("SHA-256").digest(data));
        } catch (GeneralSecurityException e) {
            throw new IllegalStateException(e);
        }
    }

    /** Short, human-readable fingerprint of a key (never shows the key itself). */
    public static String fingerprint(String keyB64) {
        String h = sha256Hex(keyB64).substring(0, 16).toUpperCase();
        return h.replaceAll("(.{4})(?!$)", "$1-");
    }

    // ---- AES-256-GCM -----------------------------------------------------------

    /** Encrypts text; result is Base64(iv || ciphertext+tag). */
    public static String encrypt(String plaintext, String keyB64) throws GeneralSecurityException {
        byte[] iv = randomBytes(GCM_IV_BYTES);
        Cipher c = Cipher.getInstance("AES/GCM/NoPadding");
        c.init(Cipher.ENCRYPT_MODE, new SecretKeySpec(B64D.decode(keyB64), "AES"),
                new GCMParameterSpec(GCM_TAG_BITS, iv));
        byte[] ct = c.doFinal(plaintext.getBytes(StandardCharsets.UTF_8));
        return B64.encodeToString(ByteBuffer.allocate(iv.length + ct.length).put(iv).put(ct).array());
    }

    /** Decrypts; throws if the ciphertext was modified in any way. */
    public static String decrypt(String ciphertextB64, String keyB64) throws GeneralSecurityException {
        byte[] all;
        try {
            all = B64D.decode(ciphertextB64.strip());
        } catch (IllegalArgumentException e) {
            throw new GeneralSecurityException("Ciphertext is not valid Base64", e);
        }
        if (all.length < GCM_IV_BYTES + 16) throw new GeneralSecurityException("Ciphertext too short");
        Cipher c = Cipher.getInstance("AES/GCM/NoPadding");
        c.init(Cipher.DECRYPT_MODE, new SecretKeySpec(B64D.decode(keyB64), "AES"),
                new GCMParameterSpec(GCM_TAG_BITS, all, 0, GCM_IV_BYTES));
        byte[] pt = c.doFinal(all, GCM_IV_BYTES, all.length - GCM_IV_BYTES);
        return new String(pt, StandardCharsets.UTF_8);
    }

    // ---- Ed25519 signatures ----------------------------------------------------

    /** Returns {publicKeyB64, privateKeyB64}. */
    public static String[] newSigningKeys() throws GeneralSecurityException {
        KeyPair kp = KeyPairGenerator.getInstance("Ed25519").generateKeyPair();
        return new String[] {
            B64.encodeToString(kp.getPublic().getEncoded()),
            B64.encodeToString(kp.getPrivate().getEncoded())
        };
    }

    public static String sign(String message, String privateKeyB64) throws GeneralSecurityException {
        Signature s = Signature.getInstance("Ed25519");
        s.initSign(KeyFactory.getInstance("Ed25519")
                .generatePrivate(new PKCS8EncodedKeySpec(B64D.decode(privateKeyB64))));
        s.update(message.getBytes(StandardCharsets.UTF_8));
        return B64.encodeToString(s.sign());
    }

    /** True only if the signature is valid; any malformed input gives false. */
    public static boolean verify(String message, String signatureB64, String publicKeyB64) {
        if (message == null || signatureB64 == null || publicKeyB64 == null) return false;
        try {
            Signature s = Signature.getInstance("Ed25519");
            s.initVerify(KeyFactory.getInstance("Ed25519")
                    .generatePublic(new X509EncodedKeySpec(B64D.decode(publicKeyB64))));
            s.update(message.getBytes(StandardCharsets.UTF_8));
            return s.verify(B64D.decode(signatureB64));
        } catch (GeneralSecurityException | IllegalArgumentException e) {
            return false;
        }
    }

    // ---- passwords -------------------------------------------------------------

    /** Format: pbkdf2_sha256$iterations$saltB64$hashB64 */
    public static String hashPassword(String password) {
        byte[] salt = randomBytes(16);
        byte[] hash = pbkdf2(password, salt, PBKDF2_ITERATIONS);
        return "pbkdf2_sha256$" + PBKDF2_ITERATIONS + "$" + B64.encodeToString(salt) + "$" + B64.encodeToString(hash);
    }

    public static boolean checkPassword(String password, String stored) {
        if (password == null || stored == null) return false;
        String[] p = stored.split("\\$");
        if (p.length != 4 || !p[0].equals("pbkdf2_sha256")) return false;
        try {
            byte[] expected = B64D.decode(p[3]);
            byte[] actual = pbkdf2(password, B64D.decode(p[2]), Integer.parseInt(p[1]));
            return MessageDigest.isEqual(expected, actual);
        } catch (IllegalArgumentException e) {
            return false;
        }
    }

    private static byte[] pbkdf2(String password, byte[] salt, int iterations) {
        try {
            PBEKeySpec spec = new PBEKeySpec(password.toCharArray(), salt, iterations, 256);
            return SecretKeyFactory.getInstance("PBKDF2WithHmacSHA256").generateSecret(spec).getEncoded();
        } catch (GeneralSecurityException e) {
            throw new IllegalStateException(e);
        }
    }

    /** Prints a password hash: java -cp WEB-INF/classes cpic.Crypto &lt;password&gt; */
    public static void main(String[] args) {
        for (String a : args) System.out.println(hashPassword(a));
    }
}
