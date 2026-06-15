# Publish to GitHub

This project is committed locally, but it is not on GitHub until you add a remote and push it.

## Check current remote

```bash
cd /Users/ekutettey/Downloads/whatsapp_sales_order_mvp/PromptLightStudio
git remote -v
```

If nothing prints, no GitHub remote is configured yet.

## Create the GitHub repo

1. Go to [github.com/new](https://github.com/new).
2. Repository name: `SimpleTeleprompter`
3. Choose public or private.
4. Do not initialize with a README, license, or `.gitignore` because this project already has them.
5. Click **Create repository**.

## Push this local project

Replace `YOUR_USERNAME` with your GitHub username or organization:

```bash
cd /Users/ekutettey/Downloads/whatsapp_sales_order_mvp/PromptLightStudio
git remote add origin https://github.com/YOUR_USERNAME/SimpleTeleprompter.git
git push -u origin main
```

If you already added the wrong remote:

```bash
git remote set-url origin https://github.com/YOUR_USERNAME/SimpleTeleprompter.git
git push -u origin main
```

## Confirm it worked

Open:

```text
https://github.com/YOUR_USERNAME/SimpleTeleprompter
```

You should see the app source, docs, scripts, and commit history.
