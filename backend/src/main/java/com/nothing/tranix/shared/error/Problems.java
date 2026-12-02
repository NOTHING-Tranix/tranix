package com.nothing.tranix.shared.error;

import java.util.List;

import com.fasterxml.jackson.annotation.JsonInclude;

/** Builds problem bodies in the exact shape of docs/api-contract.md §1. */
public final class Problems {

    /** D-39: base of the problem {@code type}; the error code is appended (OTP_INVALID → otp-invalid). */
    public static final String TYPE_BASE = "https://tranix.in/errors/";

    private Problems() {
    }

    /** {@code type} link for an error code; {@code internal-error} when there is no code. */
    public static String typeOf(String code) {
        return TYPE_BASE + (code == null || code.isBlank() ? "internal-error" : code.toLowerCase(java.util.Locale.ROOT).replace('_', '-'));
    }

    public static Problem of(ErrorCode code, String detail, List<ApiException.FieldError> fields) {
        return new Problem(typeOf(code.name()), code.title(), code.status().value(), code.name(), detail,
                fields == null ? List.of() : List.copyOf(fields));
    }

    public static Problem of(ErrorCode code, String detail) {
        return of(code, detail, List.of());
    }

    /** Error without a contract code (the app shows a generic message). */
    public static Problem internal(int status) {
        return new Problem(typeOf(null), "Something went wrong", status, null, null, List.of());
    }

    /**
     * RFC 7807 problem: {@code {type, title, status, code, detail, fields:[{field, message}]}}. Served as
     * {@code application/problem+json}.
     */
    @JsonInclude(JsonInclude.Include.NON_NULL)
    public record Problem(String type, String title, int status, String code, String detail,
                          List<ApiException.FieldError> fields) {
    }
}
