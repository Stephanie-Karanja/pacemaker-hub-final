# setup instructions for github repository

follow these steps to push your local pacemaker hub repository to github and invite your team:

### 1. create a new repository on github
1. go to [github.com](https://github.com) and log in.
2. click the **"+"** icon in the top right corner and select **New repository**.
3. name your repository (e.g. `pacemaker-hub`).
4. choose **Public** or **Private**.
5. **do not** check "Add a README file" or `.gitignore` (since your project already has them locally).
6. click **Create repository**.

### 2. push your local code to github
open your terminal or powerShell in your project root folder (`pacemaker-hub-main`) and run:

```bash
git remote add origin https://github.com/YOUR_USERNAME/YOUR_REPOSITORY_NAME.git
git branch -M main
git push -u origin main
```
*(replace `YOUR_USERNAME` and `YOUR_REPOSITORY_NAME` with your actual github username and repository name).*

### 3. invite your team
1. on your github repository page, click **Settings**.
2. click **Collaborators** in the left sidebar.
3. click **Add people** and enter your team members' github usernames or emails to invite them to collaborate!
