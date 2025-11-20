# Email Deliverability Guide - Preventing Spam

This guide helps you ensure your PromptFit workout emails reach the inbox instead of spam folders.

## 1. SendGrid Authentication (CRITICAL)

### Domain Authentication (Recommended for Production)

For best deliverability, authenticate your domain with SendGrid:

1. **Go to SendGrid Dashboard**: https://app.sendgrid.com/settings/sender_auth
2. **Click "Authenticate Your Domain"**
3. **Follow the wizard** to add DNS records:
   - **SPF Record**: Authorizes SendGrid to send emails from your domain
   - **DKIM Record**: Signs emails to prove authenticity
   - **DMARC Record**: Tells receiving servers what to do with unauthenticated emails

### Single Sender Verification (Quick Start)

If you're using a Gmail address (like `swastik.singh@gmail.com`):

1. **Go to**: https://app.sendgrid.com/settings/sender_auth/senders/new
2. **Verify your email** - SendGrid will send a verification email
3. **Click the verification link**
4. **Use this verified email** in your `SENDGRID_FROM` environment variable

**Note**: Single sender verification works but has lower deliverability than domain authentication.

## 2. Email Content Best Practices

### ✅ DO:
- Use clear, professional subject lines
- Include both HTML and plain text versions
- Use a friendly "From" name (e.g., "PromptFit" instead of just an email)
- Keep content relevant and valuable
- Include an unsubscribe option
- Use professional styling

### ❌ DON'T:
- Use spam trigger words: "FREE", "URGENT", "CLICK HERE", "BUY NOW", etc.
- Use excessive punctuation: "!!!", "???"
- Use all caps in subject lines
- Include too many links or images
- Use URL shorteners
- Send to invalid or unverified email addresses

## 3. SendGrid Account Health

### Monitor Your Reputation:
1. **Go to**: https://app.sendgrid.com/stats
2. **Check**:
   - Bounce rate (should be < 5%)
   - Spam reports (should be < 0.1%)
   - Unsubscribe rate (should be < 0.5%)

### Best Practices:
- **Warm up your account**: Start with low volume, gradually increase
- **Maintain low bounce rates**: Remove invalid emails from your list
- **Respond to spam reports**: Remove users who mark you as spam
- **Consistent sending**: Send at regular intervals, not in bursts

## 4. Technical Improvements (Already Implemented)

The code now includes:
- ✅ Plain text version of emails
- ✅ Friendly "From" name
- ✅ Proper email headers
- ✅ Professional subject line guidelines
- ✅ HTML structure best practices

## 5. Testing Deliverability

### Test Your Emails:
1. **Send a test email** to yourself
2. **Check**:
   - Does it arrive in inbox or spam?
   - Does it render correctly?
   - Are images loading (if any)?
   - Is the plain text version readable?

### Use Email Testing Tools:
- **Mail Tester**: https://www.mail-tester.com/
  - Send an email to the address they provide
  - Get a spam score (aim for 10/10)
- **GlockApps**: https://glockapps.com/
  - Test across multiple email providers
  - Check spam folder placement

## 6. Quick Checklist

Before sending production emails:

- [ ] Domain authenticated OR single sender verified
- [ ] `SENDGRID_FROM` uses verified email
- [ ] API key has "Mail Send" permission
- [ ] Subject lines are clear and professional
- [ ] Emails include plain text version
- [ ] No spam trigger words in content
- [ ] Test email arrives in inbox (not spam)
- [ ] Mail Tester score is 8+/10

## 7. If Emails Still Go to Spam

### Immediate Actions:
1. **Check SendGrid Activity**: https://app.sendgrid.com/activity
   - Look for bounces or blocks
   - Check delivery status

2. **Verify Authentication**:
   - Domain: Check DNS records are correct
   - Single Sender: Ensure email is verified

3. **Review Content**:
   - Run through Mail Tester
   - Check for spam trigger words
   - Ensure proper HTML structure

4. **Check Recipient Settings**:
   - Ask recipient to add you to contacts
   - Mark as "Not Spam" if in spam folder
   - Check email provider's spam filters

### Long-term Solutions:
- **Authenticate your domain** (not just single sender)
- **Build sender reputation** (consistent sending, low bounces)
- **Use dedicated IP** (SendGrid paid plans)
- **Monitor and improve** (track metrics, adjust content)

## 8. Current Configuration

Your current setup:
- **From Email**: Set in `SENDGRID_FROM` environment variable
- **From Name**: "PromptFit" (automatically added)
- **Plain Text**: Automatically generated from HTML
- **Headers**: Includes tracking ID

## Need Help?

- **SendGrid Support**: https://support.sendgrid.com/
- **SendGrid Docs**: https://docs.sendgrid.com/
- **Email Deliverability Guide**: https://docs.sendgrid.com/ui/sending-email/deliverability

