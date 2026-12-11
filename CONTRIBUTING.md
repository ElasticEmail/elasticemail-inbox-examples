# Contributing to the Elastic Email Inbox examples

Thanks for helping. This repository holds the same 12 examples in 12 languages, one folder per language.

## Where the examples come from

The examples here are the ones in the SDK repositories (`examples/` in [elasticemail-inbox-python](https://github.com/ElasticEmail/elasticemail-inbox-python) and the other 11). Our release pipeline writes both from one source, so a fix lands in every place at once. A pull request here is still the clearest way to show a fix: we'll move it into the pipeline and credit you in the release notes.

- A bug in an example: open a pull request, or an issue with the language, the example and what happened.
- A bug in an SDK itself: open the issue in that SDK's repository.
- An example you'd like to see: use the **Example request** template.

## Reporting a bug

Search [existing issues](https://github.com/ElasticEmail/elasticemail-inbox-examples/issues) first. If nothing matches, include:

- the language folder and the example file
- the SDK version and your language version
- the command you ran and its full output, with the API key removed

## Pull requests

1. Keep each example one file that runs on its own and reads its inputs from environment variables.
2. Change the same example in the other languages too, or say in the pull request which ones still need it.
3. Run the example you changed and paste its output in the pull request, with the API key removed.

By contributing, you agree that your work is released under the [MIT License](LICENSE) and you follow our [Code of Conduct](CODE_OF_CONDUCT.md).
