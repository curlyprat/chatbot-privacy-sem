# Project notes: do privacy worries stop people from sharing data with AI chatbots?

STAT 588, final project. These notes go through the whole project in the order I did it. Each step says what was done, the numbers, and why.

## Part 1. Where the question comes from

1. I started from a report called "Open and Emergent Problems in Agentic Privacy and Security: A Contextual Angle" (Bagdasarian, Tsai and others). It came out of Google's CAPS workshop (Contextual Agent Privacy and Security) in New York in November 2025. The report says more than 30 researchers from universities and industry took part in the workshop; the author list is about 60 people from Google, Cornell, CMU, UIUC and other places. It lists 51 open problems. Important: the report is about AI agents, which can act on their own, and it says agents are different from "traditional chatbots". My data is about chatbots, so I present it as a first step, not a direct answer about agents.
2. The report lists about 50 open problems about AI agents. Most of them are engineering problems, for example how to give an agent the right permissions, or how two agents should talk to each other safely. A survey cannot answer those.
3. Two of the problems are about people, and a survey can answer them:
   * Open problem 9.1: Do people think about privacy differently when it is an AI agent, compared with normal apps and websites?
   * Open problem 10.2: How should studies deal with the "privacy paradox", and how can they combine what people say with what people actually do?
4. The privacy paradox means people say they care about their privacy, but they still share their personal data. Studies have found this for social media and online shopping. It has not been tested much for AI chatbots.
5. The same report also says (Section 10.3) that large user studies on how people see AI agents are still missing. This is the gap my project fills.

## Part 1b. The background argument (slide 2)

* Slide 2 is one argument in four steps, not a list of facts:
  1. The puzzle: people say they care about privacy, but still share personal data. This is the privacy paradox (Norberg et al. 2007; Barth and de Jong 2017).
  2. Mixed evidence: a meta-analysis of 166 studies (Baruh et al. 2017) found that people with more privacy concern do share somewhat less information, but concern did not predict whether people use social networks at all. (Correction: an earlier draft said concern is "only weakly linked" to sharing. The paper does not say that, so I removed it.)
  2b. Most of these studies measure general privacy concern, often with the IUIPC scale.
  3. Why that happens: an attitude predicts a behavior best when both are about the same specific thing (Ajzen and Fishbein 1977). "I care about privacy online" is general. "I share my health data with ChatGPT" is specific.
  4. Why it matters now: people tell chatbots sensitive things (Zhang et al. 2024; Zufferey et al. 2025).
* This leads straight to the question: for chatbots, does it matter whether we measure general privacy concern or worry about the chatbot itself?

## Part 2. The dataset and how it was collected

6. I used a public dataset from OSF (osf.io/mqwjr). It has two files: the raw answers (answers.csv, 422 people, 116 columns) and the full questionnaire (Survey.pdf).
7. The data was collected for a published paper: Zufferey and others (2025), "AI is from the devil." Behaviors and Concerns Toward Personal Data Sharing with LLM-based Conversational Agents. It appeared in Proceedings on Privacy Enhancing Technologies (PoPETS), a peer-reviewed privacy venue.
8. How they collected the data:
   * They recruited people on Prolific, an online platform where people get paid to take surveys. Anyone in the world who speaks English fluently could join.
   * First they ran a short screening survey with 1,993 people to find out who uses chatbots. Each person got 0.15 GBP.
   * Almost everyone used chatbots, so there were too few non-users. They ran the screening survey again, only for people who said they do not use chatbots. That gave 200 more answers and 85 more non-users.
   * Then they invited people from the screening survey to the main survey. They tried to get a similar number of people in each group. Each person got 3 GBP.
   * 488 people finished the main survey. The authors removed 66 of them: people who finished in under 3 minutes, people who wrote nonsense in the open questions, and people who failed one of the two attention checks. That left 422 people.
   * An attention check is a question like "please select Very worried". It catches people who click without reading.
   * The survey ran in October and November 2024. On average it took 15 minutes and 22 seconds.
   * The ethics boards (IRB) of the authors' universities approved the study, and everyone signed a consent form first.
9. Who is in the 422:
   * 138 people use chatbot services only, like ChatGPT, Gemini or Copilot.
   * 122 people use chatbot services and also run their own chatbot model on their own computer.
   * 41 people use only their own model on their computer.
   * 121 people do not use chatbots.
   * Where they live: 32% UK, 24% other European countries, 23% South Africa, 8% USA, 6% Canada, 7% other or did not say.
   * 54% women, 43% men, 6 non-binary people, 1 did not say.
10. What the original paper did with the data: they asked four questions (do users and non-users differ in concern, what data do people share, does less detailed data feel safer, and which information sources do people trust). They answered them by comparing groups one question at a time (Mann-Whitney U tests), and by comparing average scores with t-tests. They did not use factor analysis or SEM.
11. They mention the privacy paradox as a possible explanation for some of their results, but they never test it. My project tests it.

## Part 3. The survey questions I use

12. General online privacy concern. This is a well-known scale called IUIPC (Malhotra, Kim and Agarwal 2004). The survey used the short 8-question version (Gross 2021). People rate each statement from 1 "strongly disagree" to 7 "strongly agree". It has three parts:
    * Collection, 4 statements, for example "It usually bothers me when online companies ask me for personal information."
    * Control, 2 statements, for example "Consumer control of personal information lies at the heart of consumer privacy."
    * Awareness, 2 statements, for example "Companies seeking information online should disclose the way the data are collected, processed, and used."
13. Worry about chatbots having your data. 20 questions. Each one asks how worried you would be if a chatbot could access a type of data about you. The answer goes from 1 "not at all worried" to 5 "extremely worried". The 20 data types come in 4 groups of 5:
    * identifiers: personal identifiers (name, ID number, email), account credentials (usernames, passwords), location, ethnicity or citizenship, criminal records
    * lifestyle and health: physical health, mental health, lifestyle and habits, alcohol and drugs, sexual and dating activities
    * personal traits: sexual orientation, mental state and personality, gender, age, physical traits
    * standard of living and opinions: family life, wealth, job and education, religion, political views
    Everyone answered these, users and non-users.
14. Sharing. The same 20 data types again, but now the question is how often you share this data with a chatbot. The answer goes from 1 "I never shared" to 5 "I usually share". Only chatbot users saw these questions.
15. How often people use chatbots, from "a few times a year" to "multiple times a day". I use this as a control. Someone who uses chatbots every day simply has more chances to share data, and I don't want that to be mixed up with worry.
16. The two attention-check columns are taken out before any model.

## Part 4. My research questions and what I expect

17. Research question 1 (for open problem 9.1): Is worry about chatbots a separate thing from general online privacy concern? And is it one general feeling, or does it depend on the type of data?
    * Hypothesis 1a: General concern and chatbot worry are two different things. So a model that treats them as two separate factors should fit better than a model with one factor for everything.
    * Hypothesis 1b: Worry is different for each data group (identifiers, health, traits, living), but the four groups also share one general worry. In SEM this is called a second-order factor: a factor that sits on top of other factors.
18. Research question 2 (for open problem 10.2): Among chatbot users, do people who are more concerned about privacy share less data with chatbots?
    * I name the three main paths a, b and c, the usual names in mediation (Lecture 10):
      * path a goes from general concern to chatbot worry
      * path b goes from chatbot worry to sharing
      * path c goes straight from general concern to sharing
    * Hypothesis 2: People with more general concern worry more about chatbots. So a is positive.
    * Hypothesis 3: People who worry more share less. So b is negative. If b is close to zero, worry does not change behavior, and that is the privacy paradox.
    * Hypothesis 4: General concern lowers sharing by raising worry. This is the indirect effect, a times b.
    * Hypothesis 5: Worry about each data type lowers sharing of that same type. For example, people who worry more about a chatbot having their health data share less health data.
    * Why "does worry depend on the type of data" is in RQ1 and not RQ2: it asks how the 20 worry questions group together (one factor or four), which is a measurement question. It uses all 422 people and has no arrows to sharing. H5 is different: it is about arrows from worry to sharing, among users, so it belongs in RQ2. Keeping the measurement part and the structural part apart is what the rubric asks for.
19. Why SEM, in the simplest words: we can't see "worry" directly. We only see people's answers to 20 questions, and every answer is a little noisy, like a bathroom scale that is slightly off each time you step on it. SEM looks at all the answers together, finds what they have in common (that common part is the worry itself), and sets the noise aside. Then it tests the arrows between concern, worry and sharing. The longer version:
    * Each idea (concern, worry, sharing) is measured with many survey questions, and every answer has some noise in it.
    * If I average the questions and run a regression, the noise stays in, and it makes the slopes look smaller than they really are.
    * SEM treats each idea as a factor that the questions point to, and it separates the noise. So the paths between the ideas are not made smaller.
    * SEM also lets me check first that the questions measure what they should (the measurement part), and then test the paths (the structural part), in one model.
    * The indirect effect a times b comes out of the same model.

## Part 5. How the model is estimated, and why

20. The estimator. The answers are categories like "never, rarely, sometimes", not real numbers, and many answers pile up at one end. For example, 88% of users have never shared their account credentials. The usual maximum likelihood (ML) method assumes the answers are continuous and normally spread out, which is not true here. So I use WLSMV. WLSMV first works out how the questions relate to each other while treating the answers as ordered categories (these are called polychoric correlations), and then fits the model to those. It is the standard choice for this kind of survey data. Gross (2021) also used it for this privacy scale.
21. Giving each factor a scale. A factor has no natural unit, so I have to fix one. I fix the variance of every factor to 1 (in lavaan, std.lv = TRUE). Then all the loadings, meaning how strongly each question goes with its factor, are estimated freely. It also makes it easy to test whether two factors are really the same thing, because I can fix their correlation to exactly 1 and see if the fit gets worse.
22. Identification, meaning: does the data give enough information to estimate every number in the model? Every factor has at least 2 questions, and most have 4 or 5. The two factors with only 2 questions (Control and Awareness) are fine because they are correlated with other factors. The degrees of freedom are positive in both models (338 for research question 1, 931 for research question 2), so there is more information than numbers to estimate.
23. Missing data. Non-users never saw the sharing questions. The answers are missing on purpose, not by chance, so it makes no sense to fill them in. That is why the first research question uses all 422 people, and the second one uses only the chatbot users.
24. How I judge if a model fits, with the usual cut-offs:
    * chi-square test (with this many people and questions it rejects almost every model, so I don't lean on it alone)
    * CFI and TLI, good above .95
    * RMSEA with its 90% interval, good below .06, bad above .10
    * SRMR, good below .08
    * with WLSMV I use the "scaled" versions of these
25. I also look for small bad spots inside a model that fits well overall. Two tools for this: modification indices (how much the fit would improve if I added one more path) and residual correlations (how far the model is from the real correlation between two questions). I flag residual correlations above .10.
26. For the indirect effect a times b, I use a percentile bootstrap. A product of two numbers does not have a normal shape, so the usual standard error is not reliable. The bootstrap redraws the sample 1,000 times, refits the model each time, and takes the middle 95% of the 1,000 results as the confidence interval (Lecture 10).

## Part 6. Getting and cleaning the data

27. On 1 December 2026 I downloaded answers.csv and Survey.pdf. The main OSF website was down for maintenance that evening, so I downloaded them from the OSF file server instead. OSF publishes a checksum (MD5) for each file, and both files matched, so they are exactly the original files.
28. Script R/01_clean.R turns every text answer into a number:
    * worry: not at all = 1, slightly = 2, moderately = 3, very = 4, extremely = 5
    * sharing: never = 1, rarely = 2, sometimes = 3, often = 4, usually = 5 (I checked this order on page 10 of Survey.pdf)
    * agree: strongly disagree = 1 up to strongly agree = 7
    * chatbot use: a few times a year = 1, a few times a month = 2, a few times a week = 3, once a day = 4, multiple times a day = 5
29. The script stops with an error if it finds an answer it does not recognise. This caught a mistake in my first version: I had guessed the top sharing answer was "I always share", but it is "I usually share".
30. All 422 people picked the right answer on both attention checks. That makes sense, because the authors had already removed everyone who failed.
31. Who counts as a chatbot user: someone who said yes to using chatbot services, does not use only their own model, and did not answer "I don't usually use chatbots". That gives 138 + 122 = 260 people, the same numbers as in the paper. 17 people had tried chatbots but don't use them, so the paper counts them as non-users, and I do too.
32. Among the 260 users, nobody skipped any of the questions I use.
33. Some answers are very lopsided: 88% of users never shared account credentials, 87% never shared criminal records, and 72% of all people would be extremely worried if a chatbot had their credentials. This is the reason I use WLSMV.

## Part 7. Results for research question 1 (all 422 people)

34. Script R/02_cfa.R. I fit six models, one after another. Each one changes one thing from the one before, so I can see what each change does. All use WLSMV with the factor variances fixed to 1.
    * Model 1: one factor for all 28 questions. This says general concern and chatbot worry are the same single thing.
    * Model 2: the three IUIPC parts as three factors, plus one factor for all 20 worry questions.
    * Model 3: the three IUIPC parts, plus four separate worry factors, one for each data group.
    * Model 4: like Model 3, but the four worry factors sit under one general worry factor (the second-order factor).
    * Model 5: like Model 4, but the correlation between general concern (collection) and chatbot worry is fixed to 1. This says they are the same thing.
    * Model 6 (final): Model 4 plus two error covariances, explained in step 37.
35. How well each model fits:

| Model | CFI | TLI | RMSEA [90% interval] | SRMR |
|---|---|---|---|---|
| 1. one factor for everything | .773 | .755 | .156 [.151, .160] | .152 |
| 2. IUIPC + one worry factor | .923 | .915 | .092 [.087, .096] | .092 |
| 3. IUIPC + four worry factors | .945 | .937 | .079 [.074, .084] | .076 |
| 4. four worry factors under one general worry | .939 | .932 | .082 [.077, .087] | .085 |
| 5. Model 4 with concern = worry | .852 | .836 | .127 [.123, .132] | .120 |
| 6. Model 4 + two error covariances (final) | .949 | .943 | .075 [.071, .080] | .079 |

36. I compared the models in pairs with chi-square difference tests (the scaled version for WLSMV). All of these differences have p < .001:
    * Model 1 vs Model 2: difference 481.4 on 6 degrees of freedom. One factor for everything is clearly wrong.
    * Model 2 vs Model 3: 277.2 on 15. Worry is different for each data group.
    * Model 4 vs Model 5: 184.9 on 1. Forcing concern and worry to be the same thing makes the fit much worse. So they are different.
    * Model 3 vs Model 4: 113.2 on 11. Putting the four worry factors under one general worry makes the fit a little worse.
    * Model 4 vs Model 6: 108.8 on 2. The two error covariances improve the fit.
37. Why I still keep the general worry factor (Model 4 and then Model 6), even though Model 3 fits a little better:
    * The CFI only goes down by .006. A common rule says a drop under .01 is too small to matter (Cheung and Rensvold 2002).
    * With 422 people, the chi-square test calls even very small differences significant.
    * For research question 2 I need one worry factor, so I can draw one path from worry to sharing.
38. The two error covariances. An error covariance says that two questions have something in common that their factor does not explain.
    * Personal identifiers with account credentials (.67). Both are about identity theft and hacked accounts, and most people are extremely worried about both. That is more specific than "worry about identifiers" in general.
    * "Mental health" with "mental state and personality" (.78). These two ask almost the same thing, but the survey put one in the health group and the other in the traits group.
    * Both were also among the biggest modification indices. But I added them because of what the questions say, not only because of the index. Some other big indices had no clear reason behind them (for example, credentials going with the IUIPC questions), so I did not add those.
39. Numbers from the final model (Model 6):
    * The correlation between general concern (collection) and chatbot worry is .52, with a 95% interval from .44 to .60. Chatbot worry goes even less with the control part (.23) and the awareness part (.28) of IUIPC.
    * The four worry groups load .90 to .96 on general worry. So they share a lot, but each still has its own part.
    * Each question loads between .60 and .92 on its factor.
    * Reliability (omega, which says how consistently the questions of one factor measure the same thing) is between .73 and .93. The lowest is Control, which has only 2 questions.
40. Bad spots: 66 of the 378 residual correlations are above .10. Most of them involve the credentials question, where almost everyone picked "extremely worried". I report this instead of hiding it.
41. Answer to research question 1 and open problem 9.1: worry about chatbots is linked to general online privacy concern (correlation .52), but it is clearly its own thing. People think about privacy with chatbots differently, and how worried they are depends on the type of data.

## Part 8. Results for research question 2 (the 260 users)

42. Script R/03_sem.R. Concern and worry are measured the same way as in the final model of Part 7. Sharing is built the same way as worry: four sharing factors (one per data group) under one general sharing factor. Chatbot use frequency is a control on sharing. I also added the same "mental health" error covariance for the two sharing questions.
43. My first bootstrap did not work: 456 of the 1,000 runs failed. The reason was answers that almost nobody picked. For example, only 1% of users said they usually share their account credentials, which is 2 or 3 people out of 260. When the bootstrap redraws the sample, those 2 or 3 people are often left out, so that answer has nobody in it, and the model cannot be fit. A result where almost half of the runs failed cannot be trusted, so I did not use it.
44. The fix (R/collapse.R): among the 260 users, if fewer than 10 people picked an answer, I merged it with the next answer toward the middle of the scale. For example, "often" and "usually" became one answer for credentials sharing. The answers stay in the right order. This changed 11 of the 44 questions. I used the same merged data for the extra check in step 49.
45. After merging, the results barely changed (a stayed .43, b went from -.33 to -.32, c went from .07 to .06). So the merging does not change the story.
46. Fit of the model: CFI .954, TLI .954, RMSEA .048 [.043, .053], SRMR .083. This is good. SRMR is just above .08.
47. The paths, in standardized units, with 95% intervals:
    * a, general concern to chatbot worry: .43 [.31, .54]. Hypothesis 2 is supported.
    * b, chatbot worry to sharing: -.32 [-.46, -.19]. People who worry more share less. Hypothesis 3 is supported.
    * c, general concern straight to sharing: .06 [-.07, .19]. Not significant.
    * chatbot use to sharing: .35 [.24, .46]. People who use chatbots more share more.
    * The model explains 18% of the differences in worry and 21% of the differences in sharing.
48. The second bootstrap, with the merged data: 977 of 1,000 runs worked (only 23 failed, compared with 456 before). In 57 of the runs that worked, the model gave an impossible value somewhere (for example a negative variance). This happens often with small samples and category answers. The effects of general concern on sharing, on the unstandardized scale (estimate, then the 95% bootstrap interval). I report estimate and interval on the same scale; an earlier slide mixed the two scales, which I fixed.
    * direct effect (c): .06, interval [-.11, .25]. Not significant.
    * indirect effect through worry (a times b): -.16, interval [-.28, -.06]. The interval does not include zero, so hypothesis 4 is supported.
    * total effect (direct plus indirect): -.09, interval [-.25, .08]. Not significant.
    * Standardized versions: direct .06, indirect -.14, total -.08.
49. Hypothesis 5 (R/04_domain.R): does worry about one data group go with less sharing of that same group? I fit one model with four pairs (identifiers worry to identifiers sharing, and so on), each controlling for general concern and chatbot use. Yes for all four: identifiers -.22, health -.34, traits -.31, living and opinions -.33. All are significant (p < .05). The fit is good (CFI .959, RMSEA .046). So Hypothesis 5 is supported for every data group. On the slides this is on slide 15, right side.
50. A second check of the indirect effect, with a Monte Carlo interval. I take the estimates of a and b and their uncertainty, draw 20,000 random pairs of a and b, multiply each pair, and take the middle 95%. The interval is [-.25, -.08], close to the bootstrap.
51. Answer to research question 2 and open problem 10.2: whether you see a privacy paradox depends on what you measure.
    * General privacy concern has no total effect on sharing. A study that only measured general concern would conclude that the paradox holds.
    * Worry about chatbots does go with less sharing (-.32), and so does worry about each single data group (-.22 to -.34).
    * General concern only matters through chatbot worry (the indirect effect).
    * This matches an old idea from attitude research (Ajzen and Fishbein): an attitude predicts a behavior best when both are about the same specific thing. A general attitude ("I care about privacy online") predicts a specific behavior ("I share my health data with ChatGPT") poorly.
52. What I cannot claim:
    * The data comes from one survey at one point in time. Sharing could also change worry, for example people who share a lot may decide it is fine. So the paths show links, not causes.
    * Sharing is what people say they do, not a log of what they actually did.
    * The people come from Prolific, mostly the UK, other European countries and South Africa. They do not represent any country.
    * The measurement model has some bad spots (step 40).

## Part 9. The talk (19 slides)

53. The deck follows the structure of my Trust vs Distrust deck: a small section tag, a short heading, then numbered full sentences with concrete facts. Every abbreviation is spelled out on the slide where it is used.
54. Slides and rough timing (speaker notes in the deck say the same):
    * 1 Title: 0:20
    * 2 Background, what we already know: 0:45
    * 3 Where the question comes from (Google report): 0:40
    * 4 The idea: general concern vs chatbot worry, research question, why SEM: 0:40
    * 5 The dataset (who took part): 0:45
    * 6 The survey, step by step: 0:35
    * 7 What each measure contains: 0:35
    * 8 Research questions and hypotheses: 0:40
    * 9 The structural equation model (diagram): 0:40
    * 10 How the model is estimated, with the lavaan code: 0:45
    * 11 People worry most about the data they share least: 0:30
    * 12 RQ1: chatbot worry is not the same as general concern: 0:50
    * 13 Honest look at fit: 0:40
    * 14 RQ2: worry lowers sharing, general concern does not: 0:50
    * 15 General concern matters only through chatbot worry (H4, H5): 0:50
    * 16 Robustness checks: 0:30
    * 17 What this means: 0:40
    * 18 Limitations: 0:35
    * 19 References, thank you: 0:10
    * Total about 12 minutes if every note is read in full. To get to 10 minutes, say less on slides 5 to 7 and 16, and skip the code on slide 10.
55. Before submitting: download the deck as a PDF (download button at the top right of the deck page) and upload the PDF to Canvas.

## Part 9b. Extra results added for the talk (R/05_checks.R)

56. What people worry about vs what they share, by data group (worry: mean of 5 questions, 1 to 5, all 422; shared: share of the 260 users who answered anything above "I never shared"):
    * IDs: worry 3.48, 36% ever shared
    * Health: worry 2.64, 63% ever shared
    * Living: worry 2.52, 62% ever shared
    * Traits: worry 2.09, 69% ever shared
    * Single questions: login details have the highest worry (4.51) and only 12% of users ever shared them. Job and education, and lifestyle and habits, were shared by 83%.
57. Robustness checks for the RQ2 model (standardized; concern to worry, worry to sharing, concern to sharing, indirect):
    * Main model: .43, -.32, .06 (p = .39), -.14. CFI .954, RMSEA .048
    * Rare answers not merged: .43, -.33, .07 (p = .27), -.14. CFI .953, RMSEA .049
    * No error covariances: .43, -.32, .06 (p = .39), -.14. CFI .944, RMSEA .053
    * Without the chatbot-use control: .43, -.34, .03 (p = .68), -.15. CFI .957, RMSEA .049
    * MLR, answers treated as numbers: .38, -.29, .03 (p = .65), -.11. CFI .850, RMSEA .067
    * The answer is the same every time: worry lowers sharing, general concern has no direct link.
58. Note on error covariances: the RQ1 measurement model has two (identifiers with login details; mental health with mental state). The RQ2 model has a third, the same mental-health pair for the sharing questions.

## Part 10. Questions people may ask, and short answers

57. "Why not just average the questions and run a regression?" Averages keep the noise in every answer, and the noise makes the slopes smaller. SEM separates the noise. It also lets me check the measurement before testing the paths.
58. "Why WLSMV and not ML?" The answers are 5 or 7 ordered categories and very lopsided (88% never shared credentials). ML assumes continuous, normally spread answers. WLSMV treats the answers as ordered categories.
59. "How is the model identified?" Every factor has its variance fixed to 1. Every factor has at least 2 questions, and the two factors with 2 questions are fine because they correlate with other factors. The degrees of freedom are 338 and 931, both positive.
60. "All your chi-square tests are significant. Does the model really fit?" With 28 or more questions and hundreds of people, the chi-square test rejects almost any model. CFI and TLI around .95, RMSEA .075 (research question 1) and .048 (research question 2), and SRMR around .08 say the fit is acceptable to good.
61. "Model 3 fit better than your general worry model. Why not use Model 3?" The CFI difference is only .006, under the .01 rule, and I need one worry factor for the paths in research question 2.
62. "Did you just add error covariances because the modification indices told you to?" No. I added two, and each has a reason in the question wording (the two identity-theft questions, and the two mental health questions). I left out other big indices that had no reason.
63. "Why did you merge answer categories?" Some answers were picked by fewer than 10 of the 260 users, and the bootstrap failed in 456 of 1,000 runs. After merging, 977 runs worked, and the estimates barely changed.
64. "Why only users in research question 2?" Non-users never saw the sharing questions. Their answers are missing on purpose, so there is nothing sensible to fill in.
65. "Can you say worry causes less sharing?" No. It is one survey at one point in time, and sharing could also lower worry. To show cause, you would need data over time or an experiment.
66. "How is this different from the original paper?" The paper compared groups one question at a time. It mentioned the privacy paradox but never tested it. I used factors made from many questions and tested the paradox directly.

## Part 11. References used in the talk

* [1] Norberg, P. A., Horne, D. R., & Horne, D. A. (2007). The privacy paradox: Personal information disclosure intentions versus behaviors. Journal of Consumer Affairs, 41(1).
* [2] Barth, S., & de Jong, M. D. T. (2017). The privacy paradox: Investigating discrepancies between expressed privacy concerns and actual online behavior. A systematic literature review. Telematics and Informatics, 34(7).
* [3] Baruh, L., Secinti, E., & Cemalcilar, Z. (2017). Online privacy concerns and privacy management: A meta-analytical review. Journal of Communication, 67(1).
* [4] Malhotra, N. K., Kim, S. S., & Agarwal, J. (2004). Internet users' information privacy concerns (IUIPC): The construct, the scale, and a causal model. Information Systems Research, 15(4).
* [5] Groß, T. (2021). Validity and reliability of the scale Internet users' information privacy concerns (IUIPC). Proceedings on Privacy Enhancing Technologies.
* [6] Ajzen, I., & Fishbein, M. (1977). Attitude-behavior relations: A theoretical analysis and review of empirical research. Psychological Bulletin, 84(5).
* [7] Zhang, Z., et al. (2024). "It's a Fair Game", or Is It? Examining How Users Navigate Disclosure Risks and Benefits When Using LLM-Based Conversational Agents. CHI 2024.
* [8] Zufferey, N., et al. (2025). "AI is from the devil." Behaviors and Concerns Toward Personal Data Sharing with LLM-based Conversational Agents. Proceedings on Privacy Enhancing Technologies 2025(3). Data: osf.io/mqwjr.
* Bagdasarian, E., Tsai, L., et al. (2025). Open and Emergent Problems in Agentic Privacy and Security: A Contextual Angle. Report from the Google CAPS (Contextual Agent Privacy and Security) workshop.
* Cheung, G. W., & Rensvold, R. B. (2002). Evaluating goodness-of-fit indexes for testing measurement invariance. Structural Equation Modeling, 9(2). (The ".01 CFI rule".)
* Please check volume and page numbers in Google Scholar before putting a full reference list anywhere official.

## Part 12. Abbreviations, in plain words

* SEM, structural equation modeling: a method that measures ideas we can't see directly (like worry) with several survey questions, and tests the paths between those ideas in one model.
* CFA, confirmatory factor analysis: the measurement part of SEM. It checks whether the survey questions group into the factors we expect.
* IUIPC, Internet Users' Information Privacy Concerns: a well-known survey scale for general online privacy concern.
* WLSMV, weighted least squares, mean and variance adjusted: an estimation method made for answers that are ordered categories, like 1 to 5.
* ML, maximum likelihood: the default estimation method, which assumes smooth, normally spread answers.
* CI, confidence interval: the range where the true value probably is.
* df, degrees of freedom: how much extra information the data has beyond what the model needs.
* CFI, comparative fit index, and TLI, Tucker-Lewis index: compare my model with a model where nothing is related. Above .95 is good.
* RMSEA, root mean square error of approximation: how far off the model is, per degree of freedom. Below .06 is good.
* SRMR, standardized root mean square residual: the average gap between the real correlations and the model's correlations. Below .08 is good.
* Δχ², chi-square difference test: tests whether one model fits worse than another.
* R squared: the share of the differences in a variable that the model explains.
* OSF, Open Science Framework: a free website where researchers share data.
* PoPETS, Proceedings on Privacy Enhancing Technologies: a peer-reviewed privacy venue.
* IRB, Institutional Review Board: the university ethics board that approves studies with people.
* CAPS, Contextual Agent Privacy and Security: the name of the Google workshop that wrote the open problems report.
* LLM, large language model: the kind of AI behind chatbots like ChatGPT.

## Part 13. Corrections after a methods review (2 December 2026)

A reviewer checked the analysis. I verified each point myself before changing anything. All of them held up.

59. Robust fit. lavaan gives two corrections of CFI and RMSEA: "scaled" and "robust". lavaan recommends the robust ones. I had reported only the scaled ones. For the final measurement model: scaled CFI .949 and RMSEA .075, robust CFI .842 and RMSEA .110 [.103, .118]. By the robust numbers the fit is poor. Every measurement model is poor on the robust numbers (robust CFI from .572 for one factor to .842 for the final model). The slides now show both.
60. For the RQ2 model the robust indices cannot be computed. The reason: the polychoric correlation matrix of the 260 users is not positive definite (smallest eigenvalue -.06). The fitted model itself passes lavaan's admissibility check, so the estimates are usable, but the fit picture is incomplete.
61. The "correlation = 1" model (old Model 5) is not admissible: its latent covariance matrix is not positive definite (smallest eigenvalue -.20). So its chi-square test (184.9 on 1 df) is not a clean test, and I removed it from the slides. The evidence that concern and worry are different is now: (a) separate factors fit much better than one factor (Model 1 vs 2: 481.4 on 6 df, both models admissible), and (b) their correlation is .52 with a 95% interval of .44 to .60, far from 1. On the slides the models are now numbered 1 to 5, and the final model is Model 5.
62. Wording. A confidence interval that includes zero means we are uncertain, not that there is no link. The total association of concern with sharing is -.09 [-.25, .08]: it could be zero or somewhat negative. So I no longer say "no overall link" or "the paradox holds". And with one survey, the indirect effect is an indirect association, not a proven mechanism (Maxwell and Cole 2007 make this point about mediation with cross-sectional data).
63. Name of the predictor. In RQ2, concern is only the 4 data-collection statements of IUIPC, not the whole scale. The slides now say "data-collection concern" there.
64. Omega for the IDs worry factor. My first omega ignored the error covariance between identifiers and login details. Counting it, IDs omega is .81 (was .85). The other factors have no error covariance inside them, so they do not change.
65. Identification. Positive degrees of freedom are needed but are not enough. The better evidence: each factor has enough questions, factor variances are fixed to 1, and lavaan's information matrix is positive definite (smallest eigenvalue of the parameter covariance matrix above zero), so every parameter can be estimated.
66. Open problem 9.1 asks about agents versus normal apps. This data does not compare those, so 9.1 is motivation, not something this project answers. The slides now say that.
67. Holm correction for H5: the four data-group paths stay significant after correcting for testing four paths (the largest p is .032 for IDs, which is the last one tested, so it is compared with .05).
68. Bootstrap check (R/06_boot_check.R). "Converged" does not mean "valid": a draw can converge but give an impossible value, like a negative variance. I reran the bootstrap and saved every draw with a flag for admissible or not. Out of 1,000 draws: 15 failed, 55 converged but were not admissible, and 930 were clean. (The earlier lavaan run had 23 failed and 57 non-admissible; the slide used to say only "977 converged", which hid the 57.)
69. The intervals with and without the 55 non-admissible draws (unstandardized):
    * indirect: [-.28, -.07] with only clean draws, [-.28, -.07] with all converged draws
    * total: [-.26, .06] clean, [-.27, .06] all converged
    * direct: [-.11, .25] both ways
    * So the non-admissible draws do not change the conclusions. The slides now use the clean draws and say all three counts.
70. Effects as now reported (unstandardized, clean-draw bootstrap CIs): direct .06 [-.11, .25], indirect -.16 [-.28, -.07], total -.09 [-.26, .06]. These replace the numbers in step 48.

## Files in the Project folder

* data/answers.csv and data/Survey.pdf: the original files from OSF (checksums match)
* R/01_clean.R: turns answers into numbers and finds the 260 users
* R/02_cfa.R: research question 1, the six measurement models
* R/collapse.R: merges answers that fewer than 10 users picked
* R/03_sem.R: research question 2, the structural model, the bootstrap and the Monte Carlo check
* R/04_domain.R: the extra check for each data group
* output/: all result tables and logs
* Note: inside the R code, Model 5 is called M4r and Model 6 is called M5_final.


## Part 14. Second methods review (2 December 2026): what changed and why

A second review found problems the first one missed. I checked each one against the code and the data before changing anything. New code: R/models.R, R/07_fixes.R, R/08_boot.R. The old scripts are unchanged so the first version can still be reproduced.

71. Use frequency was not really controlled. In 03_sem.R, freq only pointed at SHARE. lavaan fixes the covariance between an observed exogenous variable and an exogenous latent factor to zero by default, so the model assumed freq had nothing to do with COLL or WORRY. You can see it in the df: 931 = 990 sample statistics minus 59 parameters, with no room for a COLL ~~ freq term. Fix: COLL ~ freq, WORRY ~ COLL + freq, SHARE ~ WORRY + COLL + freq. Now a, b and c are all adjusted for freq. The new paths are small: freq to COLL −.10 [−.24, .03], freq to WORRY −.04 [−.16, .07], freq to SHARE .32 [.22, .43].
72. Matched items. The same 20 data types appear in the worry and sharing questions, so worry about health and sharing of health can share something beyond the two big factors. Fix: residual covariance between each w_ item and its s_ item. Letting all 20 be free gives an invalid solution (one residual correlation above 1 in size, for family life). One value per topic is admissible: ID −.68, LH −.42, PE −.29, SO −.41. All four are negative. A single value for all 20 fits about as well (scaled difference test p = .17, run with the old links still in), and gives the same b (-.30). I kept one value per topic.
73. The three old within-scale links (w_id1 ~~ w_id2, w_lh2 ~~ w_pe2, s_lh2 ~~ s_pe2) were added from modification indices. Together with the matched pairs they make the residual covariance matrix not positive definite (smallest eigenvalue about -.07 to -.12), so they were dropped. With the pairs and without the old links, the smallest eigenvalue is .32.
74. Robust fit. Still not computable for the whole SEM: the 260-user polychoric matrix has smallest eigenvalue -.06 (it is the data, not the model). So I fitted the concern half (24 items) and the sharing half (20 items) as separate CFAs on the same 260 users, where robust indices exist. Concern: robust CFI .753, RMSEA .158. Sharing: robust CFI .854, RMSEA .137. Both are poor. Scaled indices for the revised SEM: CFI .948, RMSEA .051, SRMR .084; 209 of 946 residual correlations above .10.
75. Small sample for the model: 245 free parameters before equality constraints, 229 unique, 167 of them thresholds, n = 260. The non-positive-definite input matrix and the bootstrap failures are signs of this. Stated on the slides as a limitation.
76. One overall factor. Four correlated groups fit better than the second-order structure in the SEM (scaled difference 83.1 on 31 df, p < .001). Kept the second-order version for a single b path, and added topic-level paths as a check: ID −.19 [−.39, .02], LH −.33 [−.46, −.20], PE −.30 [−.44, −.17], SO −.32 [−.46, −.18]. ID is the only uncertain one.
77. Arrow direction. Reversing a (WORRY -> COLL) gives the same chi-square (1563.2 on 928 df). The indirect path then goes through COLL and is .02 [−.04, .08]; the total for WORRY is −.28 [−.41, −.16]. So the direct/indirect split depends on the arrow order. H4 is now described as following from H1 and H2, not as a separate test.
78. Bootstrap. One run of 1,000 draws with every draw saved: 0 failed, 28 converged but not admissible (post.check or a non-positive-definite residual matrix), 972 clean. Both intervals come from this same run. The first pass used nlminb (capped at 3,000 iterations); 244 draws stopped early (false convergence), so R/08b_boot_retry.R refits those same resamples with BFGS. On the full data both optimizers agree to 1e-6. Indirect: all converged [−.22, −.06], clean only [−.22, −.06].
79. One scale. Every path on the slides is now standardized (std.all), with percentile intervals from the clean draws. Before, H1/H2 were standardized and H3/H4 unstandardized.
80. Same people. The descriptives slide now uses the 260 users for both charts. The concern questions work about the same way for users and non-users (equal thresholds p = .054; adding equal loadings p = .30), so the 422-person CFA is a fair check for the 260 users.
81. The new estimates (standardized, 95% bootstrap intervals from clean draws): a +.43 [.28, .55], b −.31 [−.45, −.16], c +.05 [−.11, .21], indirect −.13 [−.22, −.06], total −.08 [−.22, .07]. R2: WORRY .19, SHARE .20.
