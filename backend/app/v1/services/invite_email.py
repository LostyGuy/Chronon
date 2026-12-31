"""Text and layout of the account invitation email.

Brevo fills in {{params.link}} and {{params.expires}} for each recipient.
Email apps ignore most CSS, so the layout uses tables and inline styles.
"""

INVITE_SUBJECT = "Zaproszenie do Chronon / Your Chronon invitation"

INVITE_TEXT = """\
Masz zaproszenie do Chronon

Chronon to plan zajęć Twojej grupy w jednym miejscu: godziny, sale i zmiany.

Ustaw hasło, aby utworzyć konto:
{{params.link}}

Link jest ważny do {{params.expires}} i działa tylko raz.
Nie spodziewasz się tego zaproszenia? Po prostu zignoruj tę wiadomość.

Dołącz do społeczności testerów na Discordzie, aby zgłaszać błędy i pomysły:
https://discord.gg/QQK7a5KCK6

---

You're invited to Chronon

Chronon keeps your group's timetable in one place: times, rooms and changes.

Set your password to create your account:
{{params.link}}

The link is valid until {{params.expires}} and works only once.
Not expecting this invitation? Just ignore this message.

Join the testers' community on Discord to report bugs and share ideas:
https://discord.gg/QQK7a5KCK6
"""

INVITE_HTML = """\
<!DOCTYPE html>
<html lang="pl">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Zaproszenie do Chronon</title>
</head>
<body style="margin:0; padding:0; background-color:#f1f5f9;">
  <!-- Preview text shown in the inbox -->
  <div style="display:none; max-height:0; overflow:hidden;">
    Ustaw hasło, aby utworzyć konto. Set your password to create your account.
  </div>
  <table role="presentation" width="100%" cellpadding="0" cellspacing="0" style="background-color:#f1f5f9;">
    <tr>
      <td align="center" style="padding:24px 12px;">
        <table role="presentation" width="100%" cellpadding="0" cellspacing="0" style="max-width:520px; background-color:#ffffff; border-radius:14px; overflow:hidden; font-family:'Segoe UI',Roboto,Helvetica,Arial,sans-serif;">

          <tr>
            <td style="background-color:#121317; padding:20px 32px;">
              <table role="presentation" cellpadding="0" cellspacing="0">
                <tr>
                  <td><img src="https://app.chronon.com.pl/favicon.png" width="36" height="36" alt="" style="display:block; border:0;"></td>
                  <td style="padding-left:12px; font-size:22px; font-weight:700; color:#ffffff;">Chronon</td>
                </tr>
              </table>
            </td>
          </tr>

          <!-- Polski -->
          <tr>
            <td style="padding:32px 32px 28px;">
              <h1 style="margin:0 0 12px; font-size:24px; line-height:1.3; color:#0f172a;">Masz zaproszenie do Chronon</h1>
              <p style="margin:0 0 24px; font-size:16px; line-height:1.6; color:#475569;">
                Chronon to plan zajęć Twojej grupy w jednym miejscu: godziny, sale i zmiany.
                Ustaw hasło, aby utworzyć konto.
              </p>
              <table role="presentation" cellpadding="0" cellspacing="0">
                <tr>
                  <td style="background-color:#2563eb; border-radius:10px;">
                    <a href="{{params.link}}" style="display:inline-block; padding:14px 28px; font-size:16px; font-weight:600; color:#ffffff; text-decoration:none;">Ustaw hasło</a>
                  </td>
                </tr>
              </table>
              <p style="margin:24px 0 0; font-size:14px; line-height:1.6; color:#64748b;">
                Link jest ważny do <strong>{{params.expires}}</strong> i działa tylko raz.<br>
                Nie spodziewasz się tego zaproszenia? Po prostu zignoruj tę wiadomość.
              </p>
            </td>
          </tr>

          <tr>
            <td style="padding:0 32px 32px;">
              <table role="presentation" width="100%" cellpadding="0" cellspacing="0" style="background-color:#f1f5f9; border-radius:10px;">
                <tr>
                  <td style="padding:16px 20px; font-size:14px; line-height:1.6; color:#475569;">
                    <strong style="font-size:16px; color:#0f172a;">Dołącz do społeczności testerów</strong><br>
                    Zgłaszaj błędy, podsuwaj pomysły i rozmawiaj z innymi testerami.<br>
                    <a href="https://discord.gg/QQK7a5KCK6" style="color:#2563eb; font-weight:600;">Wejdź na nasz Discord</a>
                  </td>
                </tr>
              </table>
            </td>
          </tr>

          <!-- English -->
          <tr>
            <td lang="en" style="padding:24px 32px; border-top:1px solid #e2e8f0;">
              <p style="margin:0 0 6px; font-size:16px; font-weight:700; color:#0f172a;">You're invited to Chronon</p>
              <p style="margin:0; font-size:14px; line-height:1.6; color:#475569;">
                Chronon keeps your group's timetable in one place: times, rooms and changes.
                <a href="{{params.link}}" style="color:#2563eb; font-weight:600;">Set your password</a>
                to create your account. The link is valid until <strong>{{params.expires}}</strong>
                and works only once. Not expecting this? Just ignore this message.
              </p>
              <p style="margin:12px 0 0; font-size:14px; line-height:1.6; color:#475569;">
                Join the testers' community to report bugs and share ideas:
                <a href="https://discord.gg/QQK7a5KCK6" style="color:#2563eb; font-weight:600;">join our Discord</a>.
              </p>
            </td>
          </tr>

          <tr>
            <td style="padding:20px 32px; background-color:#f8fafc; border-top:1px solid #e2e8f0; font-size:12px; line-height:1.6; color:#64748b;">
              Przycisk nie działa? Skopiuj ten link / Button not working? Copy this link:<br>
              <a href="{{params.link}}" style="color:#2563eb; word-break:break-all;">{{params.link}}</a>
            </td>
          </tr>

        </table>
      </td>
    </tr>
  </table>
</body>
</html>
"""
