# Supabase Auth: Leaked Password Protection

Project: EasyReach  
Supabase project reference: `kgkqnvfsgalyhdxqcffl`

## What this setting does

Supabase Auth can reject new or changed passwords found in the Have I Been Pwned Pwned Passwords corpus. Supabase performs the check during password signup and password changes; the application must not send passwords to a custom screening service.

Supabase currently documents this feature as available on the Pro plan and above.

## Enable it in the Supabase Dashboard

1. Open the EasyReach Supabase project.
2. Go to **Authentication**.
3. Open **Sign In / Providers**.
4. Select the **Email** provider.
5. Find **Prevent use of leaked passwords** (the label may be shown as Leaked Password Protection).
6. Enable it and save the provider settings.
7. Re-run the Supabase Security Advisor and verify that the leaked-password warning is gone.

If the setting is unavailable, confirm the project's subscription. Supabase documents leaked-password protection as a Pro-plan-and-above feature. Do not try to emulate the check in browser code.

## Management API alternative

A project owner can use a Supabase Management API access token with the minimum Auth configuration permissions. Keep the token in a private shell session; never commit it or paste it into application code.

```bash
export SUPABASE_ACCESS_TOKEN='YOUR_MANAGEMENT_API_TOKEN'
export SUPABASE_PROJECT_REF='kgkqnvfsgalyhdxqcffl'

curl --fail-with-body --silent --show-error \
  --request PATCH \
  --url "https://api.supabase.com/v1/projects/${SUPABASE_PROJECT_REF}/config/auth" \
  --header "Authorization: Bearer ${SUPABASE_ACCESS_TOKEN}" \
  --header 'Content-Type: application/json' \
  --data '{"password_hibp_enabled":true}' \
  | jq -e '.password_hibp_enabled == true' >/dev/null
```

Verify the value without printing the rest of the Auth configuration:

```bash
curl --fail-with-body --silent --show-error \
  --request GET \
  --url "https://api.supabase.com/v1/projects/${SUPABASE_PROJECT_REF}/config/auth" \
  --header "Authorization: Bearer ${SUPABASE_ACCESS_TOKEN}" \
  | jq -e '.password_hibp_enabled == true'
```

## If the project cannot enable it yet

Use the following interim controls in **Authentication → Sign In / Providers → Email**:

- Set a minimum password length of at least 12 characters.
- Require mixed character classes where appropriate.
- Keep email verification enabled.
- Encourage unique passwords and password managers.
- Enable MFA for privileged accounts.

These controls do not replace breached-password screening. Revisit the setting after the project is on a supported plan.

## References

- [Supabase Password Security](https://supabase.com/docs/guides/auth/password-security)
- [Supabase Auth configuration API](https://supabase.com/docs/reference/api/v1-update-auth-service)
