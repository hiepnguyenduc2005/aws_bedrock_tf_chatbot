# Temperature and Top-p (Nucleus) Sampling — Explanation

This document explains how `temperature` and `top_p` (nucleus sampling) affect the behavior of large language models (LLMs), how they interact, and practical guidance for choosing values for different use cases.

## Intuition: what these knobs do

- Temperature
  - Temperature controls how much the model favors high-probability tokens vs exploring lower-probability ones.
  - Concretely, the model computes token logits and converts them to probabilities using a softmax. Temperature T rescales logits before softmax: softmax(logits / T).
  - Smaller T (e.g., 0.0–0.3) sharpens the distribution — the model picks the highest-probability token more often (more deterministic).
  - Larger T (e.g., 1.0–2.0) flattens the distribution — the model samples more from lower-probability tokens (more diverse / creative but also noisier).

- Top-p (nucleus sampling)
  - Top-p selects from the smallest set of tokens whose cumulative probability mass is at least p.
  - For example, `top_p = 0.9` means: sort tokens by probability, take the top tokens until their cumulative probability >= 0.9, then sample from those tokens (using the temperature-adjusted distribution or raw probabilities depending on implementation).
  - Lower `top_p` (e.g., 0.6–0.8) forces the model to pick from a smaller, higher-confidence subset; higher values (close to 1.0) allow more variety.

## How they interact

- Both knobs control randomness but in complementary ways:
  - Temperature controls how strongly the model favors higher-probability tokens across the whole distribution.
  - Top-p constrains the sampling support to a subset of likely tokens (the nucleus) and discards the long tail.
- Typical patterns:
  - Low temperature + low top_p → very deterministic, low risk, good for precise factual answers or code generation.
  - Medium temperature + medium/high top_p → balanced creativity and coherence, good for explanations or assistant-style prose.
  - High temperature + high top_p → highly creative but more likely to hallucinate or produce incoherent outputs.
- Many systems use top-p together with temperature because top-p prevents extremely low-probability tokens from being sampled even if temperature is high.

## Practical guidance and recommended ranges

- Deterministic / Reproducible results (e.g., unit test text, SQL/code generation):
  - temperature ≈ 0.0 (or 0.1)
  - top_p ≈ 0.8–1.0 (top_p has less effect when temperature is 0)
  - Use beam search or greedy decoding where supported for exactness.

- Concise, factual answers (assistant/FAQ):
  - temperature ≈ 0.0–0.3
  - top_p ≈ 0.8–0.95

- Balanced creative assistant (good default for chatbots):
  - temperature ≈ 0.6–0.9
  - top_p ≈ 0.9–0.95

- Highly creative writing (story, brainstorming):
  - temperature ≈ 1.0–1.5
  - top_p ≈ 0.9–1.0

- Safety note: higher temperature and top_p increase the chances of unexpected or unsafe outputs. Use lower values for safety-critical tasks.

## Examples (pseudo-code / JSON for model calls)

A typical Bedrock-like call body (the exact parameter names may vary by provider):

```json
{
  "messages": [...],
  "max_tokens": 300,
  "temperature": 0.7,
  "top_p": 0.95
}
```

In Python (boto3-style) you might set:

```python
response = bedrock.invoke_model(
    modelId=model_id,
    contentType='application/json',
    accept='application/json',
    body=json.dumps({
        "messages": messages,
        "max_tokens": 300,
        "temperature": 0.7,
        "top_p": 0.95,
    })
)
```

For deterministic output (e.g., SQL generation) use:

```json
{"temperature": 0.0, "top_p": 1.0}
```

## Edge cases and tips

- Temperature 0 vs rounding
  - Some providers treat `temperature = 0` as a special flag to do greedy decoding (always pick highest probability). Others may sample deterministically by rounding; check provider docs.

- Short outputs
  - When generating very short outputs (1–3 tokens), sampling variance makes a disproportionate difference. For predictable short answers prefer `temperature = 0`.

- Long outputs and drift
  - With high temperature, the model may drift or lose coherence over long generation lengths. Reduce temperature or add stronger system/instruction prompts for long documents.

- Repeat suppression and sampling
  - Sampling can create repetitive loops. Many model APIs offer `presence_penalty` / `frequency_penalty` or repetition filters—use them together with temperature/top_p to reduce loops.

- Combining with safety filters and post-processing
  - If you must allow higher creativity, add content filtering and sanitization layers after generation to catch hallucinations or unsafe content.

## Quick recipes

- "Fact-checkable answer" recipe:
  - temperature = 0.0
  - top_p = 0.9
  - add instruction: "Answer concisely and cite sources when available. If unsure, respond with 'I don't know.'"

- "User-facing chat assistant" recipe:
  - temperature = 0.7
  - top_p = 0.95
  - add system prompt for style/tone

- "Brainstorming / creative ideation" recipe:
  - temperature = 1.0
  - top_p = 0.95–1.0
  - consider generating multiple samples and deduplicating

## Summary

- Temperature controls randomness by rescaling logits before softmax; lower → more predictable, higher → more varied.
- Top-p restricts sampling to the smallest set of tokens whose cumulative probability meets p — it trims the long tail.
- Use low temperature for correctness, moderate for chat, and higher for creative writing. Combine top-p with temperature to avoid pathological low-probability picks.

