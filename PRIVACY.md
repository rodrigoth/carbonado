# Privacy policy

Last updated: 2026-12-29

Carbonado Budget is a personal budget app. This policy covers the GUI and the CLI.

## Summary

- The authors of Carbonado do not receive your data. There is no Carbonado account or server.
- The app has no ads, no analytics and no crash reports.
- Your data leaves your device only if you use sync, the AI chat or a report on GitHub, or if you give an AI agent or a script access.

## Data on your device

Carbonado stores what you enter or import: accounts, transactions, categories, budgets, notes, settings and the history of changes. This data is in an encrypted database, unlocked by your password or by an agent token you create.

- The addresses, models and API keys of your AI providers are in the same encrypted database.
- The address, user name and password of your sync server are in a separate encrypted file. For some services, such as Koofr, the user name is your email address.
- The name you choose for yourself, the names of your agent tokens and the language of the app are not encrypted.

Items you delete in the app are hidden, but stay in the encrypted database and its history.

Files you save yourself are saved where you choose. Backups are encrypted. Other files, such as your recovery code, are not encrypted by Carbonado.

## Sync

Sync is optional. You choose where the synced data is kept: Koofr, your own NAS or another WebDAV server. Your data is sent when you connect or join a device and when you start a sync.

After you connect, the app also contacts the server by itself to check for changes from your other devices. This check does not send your budget.

- Your budget is encrypted before it is sent. The server cannot read it.
- The name you choose for yourself and the names of your agent tokens are sent without this encryption.
- The server receives the user name and password you entered for it, and can see your IP address. For Koofr, this is your email address and the password generated for Carbonado.
- With an `http://` address, the user name and password are not encrypted on the network.
- The authors of Carbonado do not receive your email address or your password.

**Create account** and **Open Koofr** open the Koofr website in your browser. Carbonado does not add any data to them. You create the account with Koofr, not with Carbonado.

The privacy policy of the company or person who runs the server applies.

## AI chat

The AI chat is optional. It needs a provider that you add yourself, in the cloud or on your own computer. The answers are created by the AI model of that provider.

When you ask a question, Carbonado sends to this provider:

- your question and the current conversation;
- the budget data needed for the answer: names and balances of accounts, categories, planned and real amounts, net worth, and transactions with their date, budget month, amount and payee;
- your API key, if you saved one.

Carbonado also contacts the provider, with your API key, to get its list of models.

Your notes, the history of changes, the staged imports and your password are not sent. Carbonado does not save the conversation.

The provider can also see your IP address. Its privacy policy applies, and Carbonado does not check how it uses or keeps your data. With an `http://` address outside your computer, the data and the API key are not encrypted on the network.

## Agents and scripts

An AI agent or a script can read and change your budget with an agent token that you create. It can see the address of your sync server, but not your user name or password. You can revoke a token at any time. Carbonado does not control what the agent or the script does with the data.

## Reports on GitHub

**Report inappropriate content** opens a page on GitHub in your browser. Carbonado does not add any data to it. What you write there is public, and the privacy policy of GitHub applies.

## App stores

If you install Carbonado from an app store, the store can collect data about the installation. Its privacy policy applies.

## Your choices

- See and change your data in the app.
- Stop using sync or remove an AI provider at any time.
- Delete all the data on the device by deleting the data folder of the app. The [README](README.md#installation) gives its location. If you installed the app from the Microsoft Store, uninstall it instead.
- Remove the sync account in the app to delete its saved address, user name and password from the device.
- Delete the synced data by deleting its folder on the server. For Koofr, the folder is `carbonado`.
- Ask the AI provider about the data it received.

## Changes

A new version of this policy is published on this page, with a new date.

## Contact

Open an issue on [GitHub](https://github.com/rodrigoth/carbonado/issues). Issues are public: do not include private data.
