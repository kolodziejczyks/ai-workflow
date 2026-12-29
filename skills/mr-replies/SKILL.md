---
name: mr-replies
description: Draft replies to merge request or pull request review threads, and audit replies already posted. Use when the user asks to answer, reply to, verify or check MR or PR comments or threads, or pastes an MR, PR or comment link with "draft a reply".
---

# MR replies

A reply that agrees to change code is a **promise**: the reviewer reads it as settled, and the thread often gets resolved on the strength of it. Every promise ends in a commit on the MR branch, and the commit exists before the reply claims the change.

Works the same for GitLab merge requests and GitHub pull requests. Read and post threads with whatever the session has: the host's MCP server, `glab` or `gh`.

## Steps

1. **Read the threads.** Fetch every discussion on the MR. Note each thread's language, the line it is anchored to, whether it is resolved, and the MR branch tip. When you show a comment to the user, quote it as written instead of translating it.

2. **Audit earlier promises.** For every reply already posted from the user's account that agrees to a change (often in the future tense: "I'll", "will move", "will add"), find the commit that delivers it: a SHA quoted in the thread, or the change itself on the branch tip. A promise with no delivering change is **open**, whether or not the thread is resolved. Done when every earlier promise is marked delivered (with its SHA) or open.

3. **Verify each new comment against the code** on the MR branch before answering it.
   - **Work out what a terse comment asks for.** A single word, an emoji or a pointer at a value usually means "this is wrong, use the right thing", not "delete this". Look for what should be there instead, such as data the component already has. Tell the user which reading you chose, and ask when two readings lead to different fixes.
   - **Check behaviour by running it.** A question about what a user, a browser or another program sees is not answered by reading the code. Run it, or say that it is unchecked.
   - **Do not defend an assumption.** "The rest of the code does it too" shows a habit, not a requirement. Before answering "no change needed", check whether the value is a rule or only happens to hold today.

   Done when every unanswered thread has a verdict: agree, disagree with a reason, or needs verification you could not do here.

4. **Draft.** Write in the language the user prefers for MR comments, otherwise in the thread's language. Keep it short: when the diff shows the change by itself, "done" with the SHA is enough. If the user marks AI-drafted replies with a signature, end each draft with it on its own line.
   - **Agree, and the user asked for the fix:** make the change, commit it, then write the reply in the past tense with the short SHA: "Fixed in `1a2b3c4`: …".
   - **Agree, fix not made yet:** write it as a plan, plainly marked as not done ("To do in this MR: …"), and add it to the ledger. If the user has not agreed to the change yet, ask before drafting the plan. Never write "I'll check" for them: do the check now, or bring it to the user as an open question.
   - **Disagree or explain:** state the reason with the file or spec that backs it. Before writing that something can't be done, list what actually blocks it; if it is possible at a cost, name the cost.
   - **Needs verification elsewhere:** say what has to be checked and who can confirm it, without agreeing or disagreeing yet and without promising the check on the user's behalf.

   When a fix is made, look for the same problem in the rest of the MR and report what you find to the user before calling the thread done. When the reply depends on another thread, link to that comment instead of writing "see the other thread".

   Show the drafts with a status per thread: what the reviewer asked, whether the code is changed, committed and pushed, and whether the reply is only drafted or already posted.

5. **Post only when the user orders it.** Drafts stay in chat until then. Before posting, check two things:
   - **The draft still matches the branch tip.** Drafts go stale when the code changes after they were written. Show the user any whose meaning had to change.
   - **Any quoted SHA is on the remote branch.** If it is not, ask the user to approve the push first.

   Post each reply to its own thread and leave resolving to the user.

6. **Close with the ledger.** End the turn with a list of every open promise: earlier ones from step 2 and new ones from step 4, each with its thread and the change it promises. Offer to implement them now. An empty ledger is stated as such ("no open promises").
