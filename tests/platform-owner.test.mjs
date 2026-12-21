import test from "node:test";
import assert from "node:assert/strict";
import { isSuperAdminEmail } from "../lib/platform-owner.mjs";

test("allows the configured Platform Owner email case-insensitively", () => {
  assert.equal(isSuperAdminEmail("Owner@Example.com", "owner@example.com"), true);
  assert.equal(isSuperAdminEmail(" owner@example.com ", " OWNER@EXAMPLE.COM "), true);
});

test("denies an ordinary user regardless of tenant role", () => {
  assert.equal(isSuperAdminEmail("tenant-owner@example.com", "owner@example.com"), false);
});

test("denies a logged-out user", () => {
  assert.equal(isSuperAdminEmail(null, "owner@example.com"), false);
  assert.equal(isSuperAdminEmail(undefined, "owner@example.com"), false);
});

test("fails closed when SUPER_ADMIN_EMAIL is missing or blank", () => {
  assert.equal(isSuperAdminEmail("owner@example.com", undefined), false);
  assert.equal(isSuperAdminEmail("owner@example.com", ""), false);
  assert.equal(isSuperAdminEmail("owner@example.com", "   "), false);
});
