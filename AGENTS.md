# AGENTS.md

## Source Control

Agents should never execute `git` commands that modify state (no `git commit`, no `git push`, etc).


## Stories

The stories, or cards, for work to be done are stored in the `project-board` directory, and use a tool called [markban](https://github.com/dswisher/markban).

- Columns are directories: `1-backlog`, `2-todo`, `3-in-progress`, `4-done`, `5-archive`. A card moves by moving its file.
- Work on the card in `3-in-progress` unless told otherwise. Check its `depends_on` cards are done first.
- Read [the book outline](book/outline.md) for the roadmap. Use the active card for scope and the preceding lab and chapter as implementation examples.
- When a card's acceptance criteria are all met, move it to `4-done` and add `done: YYYY-MM-DD` to its front matter.
- If work uncovers follow-up tasks, suggest new cards rather than expanding the current card's scope.
- `markban view project-board` shows the board in the terminal.
