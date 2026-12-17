package org.example.util;

import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;

/**
 * MD5 加盐工具。
 * 说明：MD5 本身已不适合存生产密码（应使用 BCrypt），
 * 这里作为演示"不明文存密码 + 加盐"的最小实现。
 */
public final class MD5Util {

    /** 固定盐值（生产应每用户随机盐并随密码一起存储） */
    public static final String SALT = "wms2026";

    private MD5Util() {
    }

    public static String md5(String raw) {
        try {
            MessageDigest md = MessageDigest.getInstance("MD5");
            byte[] digest = md.digest(raw.getBytes(StandardCharsets.UTF_8));
            StringBuilder sb = new StringBuilder();
            for (byte b : digest) {
                sb.append(String.format("%02x", b));
            }
            return sb.toString();
        } catch (Exception e) {
            throw new IllegalStateException("MD5 计算失败", e);
        }
    }

    /** 存储 / 校验用的加盐哈希 */
    public static String salted(String rawPassword) {
        return md5(rawPassword + SALT);
    }
}