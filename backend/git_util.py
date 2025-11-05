from git import Repo

def push_to_github(repo_path):
    try:
        repo = Repo(repo_path)
        commit_message = "Automated commit of generated Terraform script"
        if len(repo.untracked_files) > 0 or len(repo.git.diff("--name-only")) > 0:
            repo.git.add(all=True)
            repo.index.commit(commit_message)
        else:
            print("No changes to commit.")
        origin = repo.remote(name='origin')
        origin.fetch()
        if repo.head.commit != repo.commit('origin/main'):
            origin.push()
            print("Successfully pushed to GitHub!")
        else:
            print("No commits to push.")
    except Exception as e:
        print(f"Error during Git push: {e}")
