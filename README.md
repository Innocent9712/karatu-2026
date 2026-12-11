# Karatu 2026: Cloud Engineering, Months 3 and 4

Teaching materials for the AltSchool Africa Cloud Engineering track, Months 3 and 4 (Advanced Networking & Infrastructure, then IaC & Automation).

## How this repo is organised

Each week lives on its own branch, named `m<month>-w<week>`. `main` holds only what every week shares.

| Branch | Week |
|---|---|
| `m3-w1` | Networking for Cloud Engineers |
| `m3-w2` | Networking Deep Dive |
| `m3-w3` | Advanced Linux & Troubleshooting |
| `m3-w4` | Infrastructure Design Patterns |
| `m4-w1` | IaC Concepts & Terraform Basics |
| `m4-w2` | Terraform Deep Dive & Terragrunt |

Inside a week branch:

```
month-3/week-1-networking-for-cloud-engineers/
  session-1-theory/
    notes.md                 handout for the theory session
    activity-and-quiz.md     in-class activity and quiz
    slides/<deck>.pdf        copy of the slide deck
  session-2-lab/
    lab.md                   step-by-step lab guide
    files/                   scripts and cheat sheets the lab uses
```

Some weeks run as one continuous build over both sessions. Those have no session folders: `notes.md`, `activity-and-quiz.md`, `lab.md`, `slides/` and `files/` sit directly in the week folder.

## Before your first lab

Work through [`00-aws-account-setup.md`](00-aws-account-setup.md). All labs use your own AWS account in us-east-1, so finish every lab's cleanup steps to avoid charges.

## Switching weeks

```bash
git fetch
git switch m3-w1
```
