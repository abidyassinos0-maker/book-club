# Git workflow

1. Keep `main` stable; merge completed work through pull requests.
2. Start each Jira story from an up-to-date `main` branch.
3. Create one short-lived branch per story, for example `feature/BOOK-12-favorites`.
4. Commit small, clear changes and mention the Jira issue key in the commit or pull request.
5. Push the branch and open a pull request into `main` for a teammate to review.
6. Merge only after review and after resolving any conflicts.

Example commands:

```bash
git switch main
git pull origin main
git switch -c feature/BOOK-12-favorites
# make and commit your changes
git push -u origin feature/BOOK-12-favorites
```

Do not commit `.env` files, passwords, API keys, or other secrets.
