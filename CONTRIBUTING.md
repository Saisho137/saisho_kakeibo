# Contributing

Bug reports and ideas are welcome in the [issues](https://github.com/Saisho137/saisho_kakeibo/issues), and anyone can propose code in a pull request. Issues and pull requests are public: never include your real financial data, and use made-up amounts in screenshots.

## Code

Open an issue before writing code, so we agree on the change first. Then:

1. Fork the repository; the [license](LICENSE.md) allows it to propose changes.
2. `make setup` installs the dependencies and the git hooks.
3. Work on a branch and follow [Conventional Commits](https://www.conventionalcommits.org/); a hook checks it.
4. `make check` must pass: it is the same as the CI.
5. A change to the database needs a new schema version, its migration and a test (`make db-schema`).

## Ownership and license of your contribution

Kakeibo belongs to Santiago Betancur Duque, its author, and contributing does not change that. By opening a pull request you agree that:

- The contribution is your own work, or you have the right to submit it under these terms.
- You keep the copyright of what you wrote, and grant the author a perpetual, worldwide, non-exclusive, royalty-free, transferable and irrevocable license to use, modify, distribute, sublicense and relicense it, as part of Kakeibo or not, under any terms, including commercial ones.
- You get no ownership of the app, its name or its icon, no payment, and no right to distribute it. Your use of Kakeibo stays under its [license](LICENSE.md).

If you don't agree, open an issue with your idea instead of code.
