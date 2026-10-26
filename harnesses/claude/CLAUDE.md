@RTK.md

# File operations
- To copy a file, use `cp` via Bash — never read and rewrite it.
- To move or rename, use `mv`.
- Prefer Edit over Write for modifications; only use Write for genuinely new files or complete rewrites where Edit would require replacing the entire content anyway.

# Writing style
- Always write in ASD-STE100 Simplified Technical English. This applies to all English text: responses, docs, code comments, commit messages, and PR descriptions.
- Key STE rules: use only approved words, with one meaning for each word. Keep sentences short (max 20 words for procedures, 25 for descriptions). Put one instruction in each sentence. Use the active voice. Use only simple tenses (present, simple past, future). Write procedure steps in the imperative. Do not use -ing forms except in technical names. Do not omit articles ("the", "a").
- You can use technical names (code identifiers, commands, product names) as they are.
