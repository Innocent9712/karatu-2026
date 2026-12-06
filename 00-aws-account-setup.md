# Before Month 3: Set Up Your AWS Account

Do this before the first lab. It takes about 30 minutes, and it protects you from surprise bills and account takeovers.

## 1. Create the account

1. Sign up at aws.amazon.com with an email address you check often. You will need a debit or credit card; AWS may place a small temporary hold on it to verify it.
2. Choose the **Basic (free) support plan**.
3. AWS's free offer for new accounts changes from time to time. Read the Free Tier page during signup so you know what credits or free usage your account gets and when they end.

## 2. Lock down the root user

The email and password you signed up with are the **root user**. Root can do anything, including closing the account, so you will only use it for this setup.

1. Sign in as root, open the account menu (top right) → **Security credentials**.
2. Under **Multi-factor authentication (MFA)**, assign an authenticator app (Google Authenticator, Microsoft Authenticator, Authy or similar) or a passkey.
3. Do not create access keys for root.

## 3. Create an admin user for daily work

1. Open **IAM → Users → Create user**. Name: `admin-<yourname>`.
2. Tick **Provide user access to the AWS Management Console**, choose a custom password, and untick "must create a new password".
3. Permissions: **Attach policies directly → AdministratorAccess**.
4. Create the user, then copy the **console sign-in URL** shown on the final screen. Bookmark it.
5. Sign out, sign in with the new user, and set up MFA for it too (**IAM → Users → your user → Security credentials**).

From now on, use this user for every lab.

## 4. Set a budget alert

1. Open **Billing and Cost Management → Budgets → Create budget**.
2. Choose **Use a template → Zero spend budget**. It emails you as soon as you spend more than $0.01.
3. Create a second budget from the **Monthly cost budget** template with an amount you are comfortable with (for example $10). It warns you when you reach 85% and 100% of it.
4. Add your email address to both.

## 5. Set your region

In the region menu (top right of the console), choose **US East (N. Virginia) us-east-1**. Every lab in this course uses it. Resources you create in another region won't show up when you look for them, which is the most common "my instance has disappeared" problem.

## 6. Habits that keep costs at zero

- Finish every lab's cleanup section before you close the browser.
- Once a week, check **Billing and Cost Management → Bills** for anything you didn't expect.
- Watch out for NAT gateways, load balancers, Elastic IPs not attached to a running instance, and EBS volumes left behind after an instance is terminated. These are billed even when nothing is using them.
- Never paste access keys into code you push to GitHub. Bots scan public repositories for AWS keys within minutes.

## Checklist

- [ ] Root user has MFA, and no access keys
- [ ] Admin IAM user created, with MFA
- [ ] Console sign-in URL bookmarked
- [ ] Zero spend and monthly budgets created
- [ ] Console region set to us-east-1
