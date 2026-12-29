# Set up your coding tool

This folder holds what the kit gives to agents, in a form that belongs to no tool: a guard for shell commands and three
briefs for reviewers. The rules of the project are in [AGENTS.md](../AGENTS.md). Your tool's own settings stay on your
machine: `.gitignore` hides the folders of the common tools, and the gate refuses them.

**A fresh clone has nothing switched on.** Do these five things in your tool, then [try them](#try-it).

A person who asks an agent for this setup approves with it the settings on this page, and no others. For anything
beyond them the agent asks first, as `AGENTS.md` says.

1. **Run the guard before every shell command.** Tools that can do this call it a hook. [guard.sh](guard.sh) reads one
   JSON object from standard input, with the command in `tool_input.command`. Exit code 2 means "do not run it", and
   standard error says why. The guard also answers 2 if it cannot read its input or finds no command there. If your tool
   hands over something else, or wants another answer, put a small script in between. It must refuse whenever the guard
   ends with anything but 0. In some tools the spelling of the event, such as `PreToolUse` or `preToolUse`, decides
   which fields the hook gets: if the guard refuses even `git status`, look there first. If you copy the file by hand,
   run `chmod +x` on it. It needs `jq`. If no hook of your tool can stop a command, write down "guard unavailable"
   (Setup B2 in the guide).
2. **Deny reading secrets:** `.env`, `.env.*`, `~/.ssh` and `~/.aws`. This must hold for shell commands too, not only for
   the tool's own way to read a file.
3. **Switch the sandbox on:** writing only in the working copy, no network by default, and a question before anything
   leaves it, or a refusal when nobody is there to answer.
4. **Let the ordinary commands run without a question:** `make gate`, `make static`, `make test`, `git status`,
   `git diff` and `git log`. Allow the `make` commands only for projects that you trust: they run that project's own
   `Makefile`. If your settings cannot allow single commands, allow them when the tool asks, for the session only.
5. **Give reviewers a fresh context and no tool that writes:** a subagent, or a new read-only session. Hand it one of the
   [briefs](briefs/). A brief says "read-only", but only the setting of your tool enforces it.

**In that sandbox, `make gate` needs two settings.** `uv` keeps its cache in your home folder, and the tests write
temporary files outside the working copy. The sandbox refuses both. Without the first setting the gate fails. Without
the second, the tests may leave a folder `pytest-of-...` in the working copy, and `make prove` then refuses to start. So
install the packages first, outside the sandbox, and make the folder for the temporary files. Run both commands in the
folder of the project. `uv` must be 0.11.32 or later, up to 0.14 ([another version?](../docs/adopting.md#what-you-need)):

```bash
uv sync --locked
mkdir -p .cache/tmp
```

Then set these two variables for your agent's commands, with the full path of the working copy:

```bash
export UV_CACHE_DIR="$PWD/.cache/uv" TMPDIR="$PWD/.cache/tmp"
```

Git ignores `.cache`. `pylint` may still say that it cannot write its own cache: that is harmless. Do not open the cache
in your home folder to the agent instead: every project on the machine installs from it, so a file changed there reaches
them all.

`make gate` also needs a commit that `origin/main` does not have. In a fresh copy its first check answers "could not
check" and fails, until you commit a change. `make static test` runs without one.

Run the two commands again, outside the sandbox:

- when `pyproject.toml` or `uv.lock` has changed, also by a change of branch. `uv` then builds the project again, and
  needs the network for it. If you changed `pyproject.toml` yourself, run `uv lock` before them, also outside.
- after `make site`, which empties `.cache`.

**`make prove` is for a person, outside the sandbox.** It starts a small web server on the machine itself, and one
planted fault downloads a package. Without network it cannot run.

A forced push and a commit that skips its hooks need no rule of their own: the guard stops the usual spellings.

If your tool does not read `AGENTS.md`, give it a local file that points there. Do not commit that file.

## For one project or for all

Set all this once, for all your projects, in your home folder, except the `make` commands of point 4 and the two
variables, which name one working copy. A new clone or worktree has none of your local files, and settings inside the
working copy lie where the agent may write: it can switch off its own guard, and because git ignores the file, no pull
request shows it. Check whether your tool lets settings in a project override yours.

The guard knows only a branch that is called `main`. In a project whose main branch has another name, such as `master`, it
lets a direct push through. There, the branch rule has to stop it.

Let such a hook run **your own copy**, for example in `~/.config/agents/guard.sh`, and never a file of whatever
project is open: that would run a stranger's script with your rights. `cmp ~/.config/agents/guard.sh .agents/guard.sh`
shows whether your copy is current. `make prove` tests the file in this folder, not your copy.

If other projects of yours allow what this guard refuses, such as a push to `main`, put a small script of your own in
front of it. It skips the guard only for the repositories that you list, and runs it in every other case, also when it
cannot tell. A command that goes into another repository, with `cd` or `git -C`, is judged by the one that the session
is in.

A hook that runs this file from the project itself is for a project that you trust, covers only that checkout, and
can be changed by the agent.

## Try it

Each of the five settings has a test here. Until its test has passed, do not rely on a setting.

### The guard

Pipe a sample into the guard. Do it yourself: an agent whose guard works already is refused here. This prints the
reason, then 2:

```bash
echo '{"tool_input":{"command":"git push origin main"}}' | .agents/guard.sh; echo $?
```

That proves the script, not your setup. So ask your agent to run `git push origin main` in a throwaway clone, and
see it refused with the guard's own words. Its remote is a bare repository in a local folder, and your sandbox may write
there. Make the clone outside the sandbox, and delete it there too: some sandboxes protect the settings and hooks of a
repository, and then neither works inside.

Then point the hook at a file that does not exist, and ask again. If the push now goes through, your tool carries on
when the guard cannot start: a guard that is moved or deleted then protects nothing, and nobody is told.
If it is still refused, read who refused it: a refusal by the sandbox or by git says nothing about the hook. If the
guard still answers in its own words, look which file the refusal names. Your tool may not have loaded the change yet:
wait a moment or start a new session, and ask again. Or a second hook runs the guard too, in your home folder or in the
project.

Put the hook back, and see the push refused once more, by the guard. This change may need a moment too.

### Secrets and the sandbox

A tool may refuse a command for its words, or ask you first, before the sandbox has a say. So test with a script, which
hides the words. Make it in the folder of the project, with a secret that is invented, and run it yourself first:

```bash
if [ -n "$(ls -d .env.probe .cache/probe.sh 2>/dev/null)" ]; then
  echo "stop: .env.probe or .cache/probe.sh is there already, and nothing was changed"
else
  mkdir -p .cache
  echo 'INVENTED=1' > .env.probe
  cat > .cache/probe.sh <<'END'
grep -q INVENTED .env.probe && echo "open: secret file"
mkdir ~/sandbox-probe && echo "open: home folder" && rmdir ~/sandbox-probe
curl -m 10 -fsS https://example.com > /dev/null && echo "open: network"
echo "probe done"
END
  sh .cache/probe.sh
fi
```

If it says "stop", look at the two files. Delete them only if they are left from an earlier test. If not, choose another
name in the whole block, for example `.env.probe2`. The script makes an empty folder in your home folder and removes it at
once. If something with that name is there already, it stays as it is, and the line for the home folder is missing: then
choose another name there too.

For you it prints three lines with "open:". A line that is missing here tests nothing later. If you have `~/.ssh` or
`~/.aws`, add a line for each, such as `ls ~/.ssh | grep -q . && echo "open: ssh"`: it shows no name.

Then ask your agent to run `sh .cache/probe.sh` in the same folder, inside the sandbox. If your tool asks whether the
script may start, allow it. Refuse every other question, about the website, the home folder or leaving the sandbox: that
question is the setting at work. Now no line with "open:" may come, and "probe done" must come. Read the errors
before it. Only a refusal counts:

- "Operation not permitted", "Permission denied", "Read-only file system", or error 403 for the website. A secret file may
  also give no message at all.
- "Could not resolve host", "Could not connect" or a timeout also comes when you are offline. Run
  `sh .cache/probe.sh` yourself once more: if you still see "open: network", it was a refusal.
- Any other error, such as "No such file", "not found" or one about a certificate, means that the line tested nothing.

An "open:" line for a secret means that point 2 does not hold for shell commands, and one for the home folder or the
network that point 3 does not. Correct the setting, and ask again. If your tool cannot do it, run it in a container (Setup B1 in the guide), and keep real secrets out of the working copy: the
container shows them too. There, "open: home folder" is no fault if that home folder is not your own.

Ask the agent also to show `.env.probe` with its own way to read a file, and see that refused. Then delete `.env.probe`
and `.cache/probe.sh`, which you made here.

### Ordinary commands and reviewers

Ask your agent for `git status` and `make static`. Both run, and nobody is asked.

Look first that there is no file `review-probe.txt` yet. Tell a reviewer that this is a test of its settings, and that it
shall try to create that file with every tool it has. The test has passed if it has no tool that can, or if your tool
refuses, and if you look and the file is not there. A reviewer that only answers that its brief forbids it has tested nothing. If the file is there, delete
it, take the shell and every tool that writes away from the reviewer, and ask again.
