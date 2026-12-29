---
name: mr-replies
description: Draft replies to merge request or pull request review threads, and audit replies already posted. Use when the user asks to answer, reply to, verify or check MR or PR comments or threads, or pastes an MR, PR or comment link with "draft a reply".
---

# MR replies

A reply that agrees to change code is a **promise**: the reviewer reads it as settled, and the thread often gets resolved on the strength of it. Every promise ends in a commit on the MR branch, and the commit exists before the reply claims the change.

Works the same for GitLab merge requests and GitHub pull requests. Read and post threads with whatever the session has: the host's MCP server, `glab` or `gh`.

## Steps

1. **Read the threads.** Fetch every discussion on the MR. Note each thread's language, whether it is resolved, and the MR branch tip.

2. **Audit earlier promises.** For every reply already posted from the user's account that agrees to a change (often in the future tense: "I'll", "will move", "will add"), find the commit that delivers it: a SHA quoted in the thread, or the change itself on the branch tip. A promise with no delivering change is **open**, whether or not the thread is resolved. Done when every earlier promise is marked delivered (with its SHA) or open.

3. **Verify each new comment against the code** on the MR branch before answering it. Done when every unanswered thread has a verdict: agree, disagree with a reason, or needs verification outside this repository.

4. **Draft.** Write in the thread's language. If the user marks AI-drafted replies with a signature, end each draft with it on its own line.
   - **Agree, and the user asked for the fix:** make the change, commit it, then write the reply in the past tense with the short SHA: "Fixed in `1a2b3c4`: …".
   - **Agree, fix not made yet:** write it as a plan, plainly marked as not done ("To do in this MR: …"), and add it to the ledger.
   - **Disagree or explain:** state the reason with the file or spec that backs it.
   - **Needs verification elsewhere:** say what has to be checked and where, without agreeing or disagreeing yet.

5. **Post only when the user orders it.** Drafts stay in chat until then. Before posting a reply that quotes a SHA, check that the commit is on the remote branch; if it is not, ask the user to approve the push first. Post each reply to its own thread and leave resolving to the user.

6. **Close with the ledger.** End the turn with a list of every open promise: earlier ones from step 2 and new ones from step 4, each with its thread and the change it promises. Offer to implement them now. An empty ledger is stated as such ("no open promises").
