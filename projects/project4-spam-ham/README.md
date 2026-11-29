# Project 4: Document Classification (Spam vs. Ham)

**Question:** Does a spam filter trained on 2002 email still work on spam from 2026?

I train a Naive Bayes classifier on the [Apache SpamAssassin public corpus](https://spamassassin.apache.org/old/publiccorpus/) and test it on held-out SpamAssassin emails and on emails exported from my own mailbox.

## Files

- `project4_approach.qmd` / `.html`: project approach

## Data and privacy

The SpamAssassin archives are downloaded by the code into `data/`, and my own exported emails go in `my_emails/`. Both folders are git-ignored, so no personal emails are ever committed.
