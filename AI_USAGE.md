# AI usage

I used AI tools throughout this practical as collaborators. I set the direction, made the design and architecture decisions, and reviewed, shaped and tested everything that went into the repository. This file lists how I used each tool.

## Tools

- GitHub Copilot: inline completion and pair-programming in my editor.
- Claude Code: implementation and test suggestions from my instructions.
- Claude (claude.ai): design prototyping, brainstorming, critique, planning and reviews.

## Design approach

I worked design-first: I started from the user experience and built features out from there. With Claude, I created a clickable, Figma-style HTML prototype of the screens and flows. I used it to visualise each flow, try out behaviours, and choose which to keep, adding and removing states until the experience felt right. The prototype then served as my reference for building the Flutter app. No prototype code was used in the repository.

Alongside it, I proposed approaches for the wallet flow, liveness, verification gating, OTP limits, security and state management, and Claude asked questions and pointed out trade-offs. The decisions are mine and are recorded in DECISIONS.md; where I took a suggestion, I say so there. I chose the final palette from Wiremit's brand green and verified contrast with my own tests.

## Code and tests

I built the app hand in hand with Copilot and Claude Code. I set the intent and the structure, they proposed implementations, and I reviewed, corrected and shaped what they produced. Generated code is a significant share of the repository.

How I worked:

1. I decided the architecture (vertical slices, MVVM with sealed states, Riverpod without code generation, wm_ui as a separate package) and the behaviour of each feature, based on the prototype.
2. I described what I wanted, with my intent spelled out, and let the tools propose the implementation.
3. I read, ran and corrected the output, and rejected what didn't fit.
4. For tests, I wrote the cases I could identify, then used AI to suggest edge cases I had missed. I kept the ones that tested real behaviour.

Copilot was on for inline completion throughout; I accepted, edited or rejected its suggestions as I typed.

## Planning and review

Claude helped me turn the work into an ordered plan with time boxes, reviewed my repository against that plan twice, checked it before submission and helped word my submission email.

## Documentation

This file was drafted with Claude's help from my notes and edited by me.

## What I can speak to

I can explain and defend every decision and every part of the code in this repository, including the parts the tools generated.
