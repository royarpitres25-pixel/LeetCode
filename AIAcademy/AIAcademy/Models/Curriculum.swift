import Foundation

enum Curriculum {
    static let levels: [Level] = [
        Level(
            id: 1,
            title: "AI Basics",
            subtitle: "What AI actually is",
            systemImage: "sparkles",
            facts: [
                FactCard(id: 0, text: "AI is software that finds patterns in data and uses them to make decisions or predictions — no magic, just math at scale."),
                FactCard(id: 1, text: "Artificial Intelligence (AI) is the umbrella term. Machine Learning (ML) is one way to build AI: instead of hand-coding rules, you show the computer examples and let it learn the rules itself."),
                FactCard(id: 2, text: "Deep Learning (DL) is a subset of ML that uses 'neural networks' — many stacked layers of simple math units — to learn from huge amounts of data."),
                FactCard(id: 3, text: "The term 'Artificial Intelligence' was coined in 1956 at the Dartmouth Workshop, often considered the founding event of the field."),
                FactCard(id: 4, text: "Not all AI is 'smart' in the human sense — a thermostat that learns your schedule is a (very simple) form of AI."),
                FactCard(id: 5, text: "Narrow AI — what exists today — is built to do one task well, like translating text or recognizing faces. General AI, with human-level ability across every task, doesn't exist yet.")
            ],
            quiz: [
                QuizQuestion(
                    id: 0,
                    prompt: "How do AI, ML, and DL relate to each other?",
                    options: [
                        QuizOption(id: 0, text: "They're three unrelated fields"),
                        QuizOption(id: 1, text: "ML is a subset of AI; DL is a subset of ML"),
                        QuizOption(id: 2, text: "AI is a subset of ML"),
                        QuizOption(id: 3, text: "DL came before AI")
                    ],
                    correctOptionID: 1,
                    explanation: "AI is the broad goal. ML is one approach to it (learning from examples). DL is a specific kind of ML that uses layered neural networks."
                ),
                QuizQuestion(
                    id: 1,
                    prompt: "A thermostat that learns your schedule and adjusts itself is an example of:",
                    options: [
                        QuizOption(id: 0, text: "General AI"),
                        QuizOption(id: 1, text: "Narrow AI"),
                        QuizOption(id: 2, text: "Not AI at all"),
                        QuizOption(id: 3, text: "A neural network")
                    ],
                    correctOptionID: 1,
                    explanation: "It does one task well — that's narrow AI. It isn't reasoning generally about the world the way general AI would."
                ),
                QuizQuestion(
                    id: 2,
                    prompt: "Where and when was the term 'Artificial Intelligence' coined?",
                    options: [
                        QuizOption(id: 0, text: "MIT, 1970"),
                        QuizOption(id: 1, text: "Dartmouth Workshop, 1956"),
                        QuizOption(id: 2, text: "Stanford, 1980"),
                        QuizOption(id: 3, text: "Bell Labs, 1947")
                    ],
                    correctOptionID: 1,
                    explanation: "The 1956 Dartmouth Workshop is widely credited as the birthplace of AI as a field, and where the name itself was coined."
                ),
                QuizQuestion(
                    id: 3,
                    prompt: "General AI — human-level intelligence across every task —",
                    options: [
                        QuizOption(id: 0, text: "already exists in most phones"),
                        QuizOption(id: 1, text: "is what ChatGPT and Claude are"),
                        QuizOption(id: 2, text: "doesn't exist yet"),
                        QuizOption(id: 3, text: "was achieved in 2020")
                    ],
                    correctOptionID: 2,
                    explanation: "Today's most capable systems are still narrow AI — extremely good at many tasks, but not reasoning generally the way a human does across all of them."
                )
            ]
        ),
        Level(
            id: 2,
            title: "How Machines Learn",
            subtitle: "Training, weights, and loss",
            systemImage: "arrow.triangle.2.circlepath",
            facts: [
                FactCard(id: 0, text: "Training a model means showing it many examples (input + correct answer) and adjusting internal numbers called 'weights' until its guesses get closer to the correct answers."),
                FactCard(id: 1, text: "A 'parameter' is one of those adjustable numbers. GPT-3 had 175 billion of them; today's frontier models have even more."),
                FactCard(id: 2, text: "Overfitting happens when a model memorizes its training examples instead of learning general patterns — it scores great on data it's seen, but fails on new data."),
                FactCard(id: 3, text: "A 'loss function' measures how wrong a prediction was. Training is really just repeatedly nudging weights to make the loss smaller."),
                FactCard(id: 4, text: "Most models learn via 'gradient descent' — nudging every parameter a tiny bit in whichever direction reduces error the fastest."),
                FactCard(id: 5, text: "Data quality usually matters more than data quantity. A smaller, cleaner dataset often beats a huge, messy one.")
            ],
            quiz: [
                QuizQuestion(
                    id: 0,
                    prompt: "What is a 'weight' in a model?",
                    options: [
                        QuizOption(id: 0, text: "The file size of the model"),
                        QuizOption(id: 1, text: "An adjustable number the model tunes during training"),
                        QuizOption(id: 2, text: "The speed of training"),
                        QuizOption(id: 3, text: "A type of loss function")
                    ],
                    correctOptionID: 1,
                    explanation: "Weights are the model's internal dials. Training repeatedly adjusts them so predictions get closer to correct."
                ),
                QuizQuestion(
                    id: 1,
                    prompt: "Overfitting means a model:",
                    options: [
                        QuizOption(id: 0, text: "Memorized training data and fails to generalize to new data"),
                        QuizOption(id: 1, text: "Trained too slowly"),
                        QuizOption(id: 2, text: "Has too few parameters"),
                        QuizOption(id: 3, text: "Works perfectly on everything")
                    ],
                    correctOptionID: 0,
                    explanation: "An overfit model looks great on examples it has already seen, but performs poorly once it sees something new."
                ),
                QuizQuestion(
                    id: 2,
                    prompt: "What does a loss function measure?",
                    options: [
                        QuizOption(id: 0, text: "How fast the model runs"),
                        QuizOption(id: 1, text: "How wrong a prediction was"),
                        QuizOption(id: 2, text: "How many parameters exist"),
                        QuizOption(id: 3, text: "The size of the dataset")
                    ],
                    correctOptionID: 1,
                    explanation: "The loss function turns 'how wrong was this guess' into a number. Training tries to make that number as small as possible."
                ),
                QuizQuestion(
                    id: 3,
                    prompt: "Which generally matters more for a good model?",
                    options: [
                        QuizOption(id: 0, text: "A huge amount of messy, unfiltered data"),
                        QuizOption(id: 1, text: "A smaller amount of clean, well-chosen data"),
                        QuizOption(id: 2, text: "Neither — only parameter count matters"),
                        QuizOption(id: 3, text: "The programming language used")
                    ],
                    correctOptionID: 1,
                    explanation: "Clean, relevant data usually beats raw volume — garbage in, garbage out still applies to machine learning."
                )
            ]
        ),
        Level(
            id: 3,
            title: "Neural Networks & Transformers",
            subtitle: "What's actually inside a model",
            systemImage: "point.3.connected.trianglepath.dotted",
            facts: [
                FactCard(id: 0, text: "A neural network is made of layers of 'neurons' — simple units that take numbers in, multiply them by weights, add them up, and pass the result through a small nonlinear function."),
                FactCard(id: 1, text: "The 'Transformer' architecture, introduced in 2017's paper 'Attention Is All You Need', is the backbone of nearly every modern large language model, including Claude and GPT."),
                FactCard(id: 2, text: "'Attention' lets a model weigh how much every other word in a sentence matters when interpreting one specific word — e.g. figuring out which noun 'it' refers to."),
                FactCard(id: 3, text: "Text is broken into 'tokens' before a model sees it — roughly 4 characters, or about ¾ of a word, per token in English."),
                FactCard(id: 4, text: "A model's 'context window' is the maximum number of tokens it can consider at once. A longer context window lets it 'remember' more of a conversation or document."),
                FactCard(id: 5, text: "Convolutional Neural Networks (CNNs) were the classic choice for images; Transformers now dominate text and are increasingly used for images and audio too.")
            ],
            quiz: [
                QuizQuestion(
                    id: 0,
                    prompt: "What architecture powers most modern LLMs, including Claude?",
                    options: [
                        QuizOption(id: 0, text: "Transformer"),
                        QuizOption(id: 1, text: "CNN"),
                        QuizOption(id: 2, text: "Decision tree"),
                        QuizOption(id: 3, text: "Linear regression")
                    ],
                    correctOptionID: 0,
                    explanation: "The Transformer, from the 2017 'Attention Is All You Need' paper, is the architecture nearly every modern LLM is built on."
                ),
                QuizQuestion(
                    id: 1,
                    prompt: "What does 'attention' do inside a Transformer?",
                    options: [
                        QuizOption(id: 0, text: "Compresses the model to run faster"),
                        QuizOption(id: 1, text: "Weighs how relevant other tokens are to the one being processed"),
                        QuizOption(id: 2, text: "Deletes irrelevant training data"),
                        QuizOption(id: 3, text: "Controls the app's UI")
                    ],
                    correctOptionID: 1,
                    explanation: "Attention lets the model decide which other words in the input matter most for understanding the current word."
                ),
                QuizQuestion(
                    id: 2,
                    prompt: "A 'token' is roughly:",
                    options: [
                        QuizOption(id: 0, text: "One whole sentence"),
                        QuizOption(id: 1, text: "About ¾ of a word, or ~4 characters"),
                        QuizOption(id: 2, text: "Exactly one letter"),
                        QuizOption(id: 3, text: "One paragraph")
                    ],
                    correctOptionID: 1,
                    explanation: "Models don't see raw letters or whole words — they see tokens, chunks that average around 4 characters in English."
                ),
                QuizQuestion(
                    id: 3,
                    prompt: "A model's 'context window' limits:",
                    options: [
                        QuizOption(id: 0, text: "How many parameters it has"),
                        QuizOption(id: 1, text: "How much text it can consider at once"),
                        QuizOption(id: 2, text: "How fast it responds"),
                        QuizOption(id: 3, text: "Its training data size")
                    ],
                    correctOptionID: 1,
                    explanation: "The context window is the amount of text (in tokens) the model can 'see' at one time — past that, earlier content drops out of view."
                )
            ]
        ),
        Level(
            id: 4,
            title: "LLMs & Prompting",
            subtitle: "Getting good results from a model",
            systemImage: "text.bubble.fill",
            facts: [
                FactCard(id: 0, text: "Large Language Models (LLMs) predict the next token, one at a time, based on everything before it — that simple mechanism, scaled up, produces surprisingly coherent reasoning."),
                FactCard(id: 1, text: "'Hallucination' is when a model states something false with full confidence. It happens because the model is optimized to produce plausible-sounding text, not to look things up."),
                FactCard(id: 2, text: "'Prompt engineering' is wording your instructions so the model understands the task clearly — being specific, giving examples, and stating the output format all help."),
                FactCard(id: 3, text: "'Temperature' controls randomness: low temperature makes outputs more predictable and repetitive; high temperature makes them more varied, creative — and more error-prone."),
                FactCard(id: 4, text: "'Fine-tuning' adjusts a pretrained model's own weights on a smaller, specialized dataset. 'RAG' (Retrieval-Augmented Generation) instead feeds the model relevant documents at request time — no retraining needed."),
                FactCard(id: 5, text: "A 'system prompt' sets persistent instructions and behavior for a model before the user's own messages even begin.")
            ],
            quiz: [
                QuizQuestion(
                    id: 0,
                    prompt: "Hallucination means a model:",
                    options: [
                        QuizOption(id: 0, text: "Crashes unexpectedly"),
                        QuizOption(id: 1, text: "States something false with full confidence"),
                        QuizOption(id: 2, text: "Refuses to answer"),
                        QuizOption(id: 3, text: "Runs out of memory")
                    ],
                    correctOptionID: 1,
                    explanation: "Because models generate plausible-sounding text rather than looking facts up, they can state falsehoods just as confidently as truths."
                ),
                QuizQuestion(
                    id: 1,
                    prompt: "A higher 'temperature' setting makes a model's output:",
                    options: [
                        QuizOption(id: 0, text: "More random and varied"),
                        QuizOption(id: 1, text: "Always correct"),
                        QuizOption(id: 2, text: "Shorter"),
                        QuizOption(id: 3, text: "Identical every time")
                    ],
                    correctOptionID: 0,
                    explanation: "Temperature controls randomness in picking the next token — higher means more variety (and more risk of odd choices)."
                ),
                QuizQuestion(
                    id: 2,
                    prompt: "RAG (Retrieval-Augmented Generation) works by:",
                    options: [
                        QuizOption(id: 0, text: "Retraining the entire model from scratch"),
                        QuizOption(id: 1, text: "Feeding relevant documents to the model at request time"),
                        QuizOption(id: 2, text: "Lowering the temperature to zero"),
                        QuizOption(id: 3, text: "Deleting the system prompt")
                    ],
                    correctOptionID: 1,
                    explanation: "RAG looks up relevant text and hands it to the model as context, instead of changing the model's weights."
                ),
                QuizQuestion(
                    id: 3,
                    prompt: "Compared to RAG, fine-tuning:",
                    options: [
                        QuizOption(id: 0, text: "Also just feeds documents at request time"),
                        QuizOption(id: 1, text: "Adjusts the model's own weights using new training data"),
                        QuizOption(id: 2, text: "Only changes the UI"),
                        QuizOption(id: 3, text: "Is unrelated to training")
                    ],
                    correctOptionID: 1,
                    explanation: "Fine-tuning retrains (partially) on new examples, baking the new behavior into the weights themselves."
                )
            ]
        ),
        Level(
            id: 5,
            title: "Building Your Own AI App",
            subtitle: "From idea to iPhone",
            systemImage: "iphone.gen3",
            facts: [
                FactCard(id: 0, text: "You can add AI to an iPhone app two ways: call a cloud API (like Claude's) over the network, or run a model directly on-device with Apple's Core ML or the Foundation Models framework (iOS 18+)."),
                FactCard(id: 1, text: "On-device models are private — nothing leaves the phone — and work offline, but are smaller and less capable than frontier cloud models."),
                FactCard(id: 2, text: "Cloud APIs are more capable but cost money per request, need a network connection, and require protecting your API key — never ship it hardcoded inside a public app."),
                FactCard(id: 3, text: "An 'embedding' turns text or an image into a list of numbers that captures its meaning — similar things end up with similar numbers, which is how semantic search works."),
                FactCard(id: 4, text: "A 'vector database' stores embeddings so you can quickly find the most similar or related pieces of text to a query — the core of most RAG systems."),
                FactCard(id: 5, text: "Core ML lets you run models like image classifiers or object detectors directly on an iPhone's Neural Engine, often in milliseconds, with no network call at all."),
                FactCard(id: 6, text: "When building AI features, always design for failure: models can be wrong, slow, or unavailable — build real fallbacks, not just the happy path.")
            ],
            quiz: [
                QuizQuestion(
                    id: 0,
                    prompt: "Two ways to add AI to an iPhone app are:",
                    options: [
                        QuizOption(id: 0, text: "A cloud API, or an on-device model"),
                        QuizOption(id: 1, text: "Only Swift Playgrounds"),
                        QuizOption(id: 2, text: "Only Core Bluetooth"),
                        QuizOption(id: 3, text: "Only TestFlight")
                    ],
                    correctOptionID: 0,
                    explanation: "Call a model over the network (cloud API) or run one locally on the device (Core ML / Foundation Models) — each has different tradeoffs."
                ),
                QuizQuestion(
                    id: 1,
                    prompt: "An 'embedding' is best described as:",
                    options: [
                        QuizOption(id: 0, text: "A list of numbers capturing meaning"),
                        QuizOption(id: 1, text: "A compressed image file"),
                        QuizOption(id: 2, text: "A type of API key"),
                        QuizOption(id: 3, text: "A UI animation")
                    ],
                    correctOptionID: 0,
                    explanation: "Embeddings map meaning into numeric vectors, so similar content ends up numerically close together."
                ),
                QuizQuestion(
                    id: 2,
                    prompt: "A vector database is mainly used to:",
                    options: [
                        QuizOption(id: 0, text: "Store app icons"),
                        QuizOption(id: 1, text: "Quickly find similar/related pieces of data by embedding"),
                        QuizOption(id: 2, text: "Compile Swift code"),
                        QuizOption(id: 3, text: "Replace UserDefaults")
                    ],
                    correctOptionID: 1,
                    explanation: "Vector databases are built to search by meaning (embedding similarity), which is the core of most RAG pipelines."
                ),
                QuizQuestion(
                    id: 3,
                    prompt: "Why should you 'design for failure' when building AI features?",
                    options: [
                        QuizOption(id: 0, text: "Models can be wrong, slow, or unavailable"),
                        QuizOption(id: 1, text: "Apple requires it for App Store approval"),
                        QuizOption(id: 2, text: "It makes the app launch faster"),
                        QuizOption(id: 3, text: "It isn't actually necessary")
                    ],
                    correctOptionID: 0,
                    explanation: "AI calls can fail, time out, or return nonsense — a good app shows a sensible fallback instead of breaking."
                )
            ]
        )
    ]

    static let glossary: [GlossaryTerm] = [
        GlossaryTerm(id: 0, term: "AI (Artificial Intelligence)", definition: "Software that uses patterns in data to make decisions or predictions, rather than following only hand-written rules."),
        GlossaryTerm(id: 1, term: "ML (Machine Learning)", definition: "A way of building AI by training a model on examples instead of coding every rule by hand."),
        GlossaryTerm(id: 2, term: "DL (Deep Learning)", definition: "A subset of ML that uses multi-layered neural networks to learn from large amounts of data."),
        GlossaryTerm(id: 3, term: "Neural Network", definition: "A model made of layers of simple units ('neurons') that combine weighted inputs and pass them through nonlinear functions."),
        GlossaryTerm(id: 4, term: "Parameter / Weight", definition: "An adjustable number inside a model, tuned during training so its predictions get more accurate."),
        GlossaryTerm(id: 5, term: "Training", definition: "The process of showing a model examples and adjusting its weights to reduce prediction error."),
        GlossaryTerm(id: 6, term: "Loss Function", definition: "A formula that measures how wrong a model's prediction was; training tries to minimize it."),
        GlossaryTerm(id: 7, term: "Gradient Descent", definition: "The algorithm most models use to adjust weights: nudge each one slightly in the direction that reduces error fastest."),
        GlossaryTerm(id: 8, term: "Overfitting", definition: "When a model memorizes training examples instead of learning general patterns, so it fails on new data."),
        GlossaryTerm(id: 9, term: "Transformer", definition: "The neural network architecture behind nearly all modern LLMs, built around the attention mechanism."),
        GlossaryTerm(id: 10, term: "Attention", definition: "A mechanism that lets a model weigh how relevant every other token is when interpreting one token."),
        GlossaryTerm(id: 11, term: "Token", definition: "A chunk of text a model processes — roughly 4 characters, or about ¾ of a word, in English."),
        GlossaryTerm(id: 12, term: "Context Window", definition: "The maximum number of tokens a model can consider at once."),
        GlossaryTerm(id: 13, term: "LLM (Large Language Model)", definition: "A model trained to predict the next token in text, scaled up enough to produce coherent reasoning and conversation."),
        GlossaryTerm(id: 14, term: "Hallucination", definition: "When a model confidently states something false, because it's optimized for plausible text, not fact-checking."),
        GlossaryTerm(id: 15, term: "Prompt Engineering", definition: "Wording instructions to a model clearly — with specifics, examples, and desired format — to get better results."),
        GlossaryTerm(id: 16, term: "Temperature", definition: "A setting controlling randomness in a model's output; low is predictable, high is varied and riskier."),
        GlossaryTerm(id: 17, term: "Fine-tuning", definition: "Retraining a pretrained model's weights on a smaller, specialized dataset to change its behavior."),
        GlossaryTerm(id: 18, term: "RAG (Retrieval-Augmented Generation)", definition: "Feeding a model relevant documents at request time, instead of retraining it, to ground its answers."),
        GlossaryTerm(id: 19, term: "Embedding", definition: "A list of numbers representing the meaning of text or an image, so similar content ends up numerically close."),
        GlossaryTerm(id: 20, term: "Vector Database", definition: "A database optimized for finding the most similar embeddings to a query — the core of most RAG systems."),
        GlossaryTerm(id: 21, term: "Core ML", definition: "Apple's framework for running machine learning models directly on-device on iPhone/iPad, often using the Neural Engine."),
        GlossaryTerm(id: 22, term: "On-device AI", definition: "AI that runs locally on the phone itself — private and offline-capable, but generally smaller and less capable than cloud models."),
        GlossaryTerm(id: 23, term: "System Prompt", definition: "Persistent instructions given to a model before the user's own messages, shaping its behavior throughout a conversation.")
    ]
}
