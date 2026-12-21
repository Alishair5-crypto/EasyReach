/**
 * Pure Platform Owner identity check. Intentionally independent of tenant roles.
 * Missing configuration or user identity always fails closed.
 */
export function isSuperAdminEmail(userEmail, configuredEmail) {
  const expected = typeof configuredEmail === "string" ? configuredEmail.trim().toLowerCase() : "";
  const actual = typeof userEmail === "string" ? userEmail.trim().toLowerCase() : "";
  return expected.length > 0 && actual.length > 0 && actual === expected;
}
