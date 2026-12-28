---
title: "Trimming Elixir firmware images"
subtitle: "Modifying releases and treeshaking"
date: 2026-12-28
author: Frank Hunleth
draft: false
tags: ["nerves", "treeshake"]
---

Nerves has a couple of new tools for reducing firmware size. This post talks about both.

<!--more-->

Why worry about firmware size? Nerves has generally operated in a range where reducing firmware size doesn't make a meaningful difference for most users. Once you need eMMC storage or a microSD card, you're almost guaranteed to have at least 4 GB of storage given parts pricing and availability. Reducing storage needs enough to lower costs takes effort.

Reducing firmware size can help when you're sending software updates over metered connections, and it can reduce exposure to software vulnerabilities. Smaller updates obviously cost less to deliver. What's less obvious is that keeping unused code around gives attackers more code gadgets to weave into exploits. The [Hex.pm security incident](https://hex.pm/blog/security-incident-follow-up) raised concerns about the exploitability of gadgets via Elixir protocols.

## Trimming compile-time beam files

Mix releases don't include Elixir dependencies marked with `runtime: false`. That's good because it keeps out development tools like Dialyzer and Credo, but it doesn't cover libraries that provide both runtime and compile-time modules. While this isn't unique to [Igniter](https://hex.pm/packages/igniter), Igniter makes libraries that mix compile-time and runtime modules more common.

There's no easy fix, either. For example, Igniter-related Mix tasks can't be wrapped in `if` blocks that check whether Igniter is available, since those blocks are evaluated at compile time. You could move a library's Igniter tasks into a separate library that could probably be marked with `runtime: false`. But that means publishing two Hex.pm packages instead of one, which adds maintenance overhead and noise on Hex.pm. Both problems are solvable, but...

The practical solution for now is to add a pre-assembly step to the Mix release that deletes Igniter-related installers from the release inputs. Luckily, Igniter installers are all Mix tasks that live under the `Mix.Tasks` namespace. Nerves 2.0 does this by default since `Mix` tasks are never run on a target.

There were a few gotchas when implementing this. For one, all modules are listed in `.app` files, so pruning a `.beam` file also means rewriting its OTP application's `.app` file. This can't be done in place, so Nerves 2 creates a staging directory for each OTP application that needs pruning, copies or symlinks the files it needs from the original directory, and then updates the data structure passed to the Mix release assembly step to use the staging path.

If you're thinking about pruning `.beam` files after assembling the release, that's what I tried first. In addition to modifying the `.app` file, you have to remove the unneeded modules from the release startup scripts. When a release starts in embedded mode, module load errors are fatal.

## Treeshaking releases

The [Popcorn project](https://github.com/software-mansion/popcorn) created a treeshaker for Elixir projects that removes unused functions and modules. Treeshaking works by tracing function calls from known entry points and then sweeping away everything it didn't reach. This is particularly hard in Elixir and Erlang because they use `apply/3` to call functions specified by MFArg tuples. How do you even trace a function call when the function name is passed around as an atom that eventually makes its way to `apply/3`? The answer is a whole lot of [exceptions](https://github.com/software-mansion-labs/elixir-treeshake/blob/82c314af9b9009df65b4490356297be9073cfa5c/lib/treeshake/treeshake.ex#L112).

Nerves 2 has a plugin feature for adding functionality to firmware builds. One such plugin, [Nerves Treeshake](https://github.com/nerves-project/nerves_treeshake), uses the Popcorn project's treeshaking algorithm.

This code is still very experimental. It does trim firmware down, but if you don't make exceptions for IEx utilities, you'll find that a lot of runtime diagnostic functions disappear. Popcorn's treeshaking code isn't actively maintained, so you'll likely find Erlang/OTP functions that were wrongly trimmed. On the whole, it's an interesting project that's worth trying if you're looking to reduce firmware size.

Treeshaking Elixir and Erlang applications may get easier. See [EEP-81](https://www.erlang.org/eeps/eep-0081) for a proposal to reduce the prevalence of MFArgs.
