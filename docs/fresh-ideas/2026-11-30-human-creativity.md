# How humans come up with novel and useful ideas

Research notes on the cognitive and neural mechanisms of human creativity, with
primary sources. Compiled 2026-11-30.

**Source verification.** Most citations were checked during this research
against an abstract-level record (PubMed, PMC, a publisher page, or an author or
university repository). Full texts were mostly not read, so claims stick to
abstract-level findings. A few classic references were cited from prior
knowledge and not re-fetched, and their DOIs and details should be spot-checked
before reuse:

- Gentner 1983, Schacter & Addis 2007, Nielsen et al. 2013, Dietrich 2004,
  Simonton 1997, Kounios et al. 2006, Hayes 1989, Dunbar 1997.
- The Stein 1953 quotation.
- The Limb & Braun sample size and the Lacaux et al. N1-duration detail.

---

## Summary: key takeaways

1. **Creativity is defined as novelty plus usefulness.** This "standard
   definition" goes back to Stein (1953) and was named by Runco & Jaeger (2012).
   A novel idea that does not work, or does not fit the task, is not creative.
2. **Creative thought is generate-then-select.** The best-supported models share
   a two-phase core: a generative phase that retrieves and recombines stored
   knowledge, and an evaluative phase that tests the candidates against the goal.
   Guilford's divergent and convergent thinking, Geneplore, and blind variation
   with selective retention are all versions of this loop.
3. **New ideas are built from old knowledge.** Remote associations, analogy and
   conceptual combination all rearrange what is already in memory. Ideas also
   stay structured by existing categories (Ward 1994), so the first ideas tend
   to be the most typical.
4. **The brain does it with networks that usually work against each other.**
   The default mode network supports memory-based generation and the executive
   control network supports goal-directed evaluation. In creative people and
   during creative tasks the two couple, with the salience network switching
   between them (Beaty et al. 2016, 2018). Direct cortical stimulation suggests
   the default network plays a causal role (Shofty et al. 2022).
5. **Insight has a measurable neural signature.** Just before an "aha" solution
   there is an alpha burst over right posterior cortex, then a gamma burst over
   the right anterior superior temporal gyrus (Jung-Beeman et al. 2004).
   Self-reported insight answers are more often correct than analytic ones
   (Salvi et al. 2016).
6. **Breaks help, but less magically than the folklore says.** Incubation has a
   reliable, small-to-moderate effect, strongest for divergent tasks and after
   long preparation (Sio & Ormerod 2009). The specific claim that *mind
   wandering* drives it (Baird et al. 2012) has repeatedly failed to replicate.
   Sleep findings are promising but rest on small samples (Wagner et al. 2004;
   Cai et al. 2009; Lacaux et al. 2021).
7. **Expertise is necessary but also a trap.** Major creative work usually
   follows years of domain preparation (Hayes 1989), yet exposure to existing
   solutions causes fixation (Jansson & Smith 1991). Within one session, later
   ideas are more original than early ones (Beaty & Silvia 2012).
8. **Individual differences are real but modest.** Openness to experience is the
   most consistent personality correlate (Feist 1998). Intelligence correlates
   about r = .25 with divergent thinking (Gerwig et al. 2021). Originality can
   come from flexibility (switching categories) or persistence (digging deep in
   one) (Nijstad et al. 2010).
9. **Socially, creativity is recombination across sources.** The highest-impact
   science pairs mostly conventional knowledge with a few atypical combinations
   (Uzzi et al. 2013). Small teams disrupt and large teams develop (Wu et al.
   2019). Face-to-face brainstorming groups produce fewer ideas than the same
   people working alone (Diehl & Stroebe 1987).
10. **The "creative right brain" is a myth, and the field's measures are weak.**
    Creativity is not localised to one hemisphere or one region (Dietrich &
    Kanso 2010). Many neural and personality effects are small, and divergent
    thinking tests carry scoring confounds (Silvia et al. 2008).

---

## 1. What "creativity" means

- **The standard definition.** Runco & Jaeger (2012) call the definition
  "bipartite": creativity needs both *originality* (novelty, unusualness) and
  *effectiveness* (usefulness, appropriateness, value). They trace it to Stein
  (1953), who wrote that a creative work is "a novel work that is accepted as
  tenable or useful or satisfying by a group at some point in time." It was
  already treated as standard by the 1960s.
  ([Runco & Jaeger 2012](https://doi.org/10.1080/10400419.2012.650092))
- **Proposed third criterion.** Simonton argues for adding *surprise* or
  non-obviousness: an idea that is novel and useful but follows obviously from
  what is known should not count (Simonton's BVSR papers, see §3.4). This is
  debated rather than settled.
- **Levels of creativity.** Research spans everyday ("little-c") creativity
  measured with lab tasks through to eminent ("Big-C") achievement measured
  with historiometry. Findings at one level do not automatically transfer to
  the other, which matters for every section below.
- **How it is measured.** The main tools are divergent thinking tasks such as
  the Alternate Uses Task (AUT: list unusual uses for a brick), convergent
  association tasks such as the Remote Associates Test (RAT), insight problems,
  expert ratings of products (the Consensual Assessment Technique;
  [Amabile 1982](https://doi.org/10.1037/0022-3514.43.5.997)), and self-reported
  creative achievement.

## 2. Cognitive models

### 2.1 Associative theory (Mednick 1962)

- **The theory.** Mednick defined creative thinking as "the forming of
  associative elements into new combinations which either meet specified
  requirements or are in some way useful." The more mutually remote the
  elements, the more creative the result. He proposed that creative people have
  *flat* associative hierarchies (many weak associates per concept), while less
  creative people have *steep* ones (a few strong, common associates).
  ([Mednick 1962](https://doi.org/10.1037/h0048850))
- **The test it produced.** The theory gave rise to the Remote Associates Test
  (three cues such as *cottage / swiss / cake*; answer: *cheese*).
- **Mixed support.** Benedek & Neubauer (2013) found that associative
  hierarchies did *not* differ in shape between low- and high-creative people.
  The high-creative group was instead faster and produced more uncommon
  associates, which points to fluency and executive control as the drivers
  rather than hierarchy shape.
  ([Benedek & Neubauer 2013](https://pmc.ncbi.nlm.nih.gov/articles/PMC3924568/))
- **Network-science version.** Kenett, Anaki & Faust (2014) built semantic
  networks from free associations. The low-creative group's network was more
  spread out and broke into more sub-parts. The high-creative network was more
  connected and less modular, which fits a modernised Mednick.
  ([Kenett et al. 2014](https://pmc.ncbi.nlm.nih.gov/articles/PMC4051268/))

### 2.2 Divergent and convergent thinking (Guilford)

- **Origin.** Guilford's 1950 APA presidential address launched modern
  creativity research
  ([Guilford 1950](https://doi.org/10.1037/h0063487)). In his Structure of
  Intellect model, *divergent production* means generating many varied answers
  (scored for fluency, flexibility, originality and elaboration), while
  *convergent production* means finding the single best answer.
- **Current view.** Divergent thinking is treated as an indicator of creative
  *potential*, not creativity itself. Real creative work needs both modes, which
  is the point of every generate-evaluate model below.

### 2.3 Geneplore (Finke, Ward & Smith 1992)

- **The model.** In *Creative Cognition* (MIT Press, 1992), Finke, Ward & Smith
  split creative cognition into *generative* processes (memory retrieval,
  association, synthesis, transformation, analogical transfer) that build
  "preinventive structures," and *exploratory* processes (finding attributes,
  interpreting, testing hypotheses, searching for limits) that turn those
  structures into ideas. The two cycle.

### 2.4 Structured imagination and the path of least resistance (Ward 1994)

- **The experiment.** Participants asked to invent animals for another planet
  overwhelmingly produced creatures with Earth-animal traits: bilateral symmetry,
  standard sense organs and limbs. They did so even when told to go "beyond
  their wildest imagination."
  ([Ward 1994](https://doi.org/10.1006/cogp.1994.1010))
- **The model.** When people extend a concept, the default is to retrieve a
  specific, typical exemplar of the category and copy its properties. This is
  the *path of least resistance*. It explains why first ideas are conventional.
  Working from more abstract representations of the category tends to produce
  more original output. Novelty is not free-floating; it is bent by existing
  category structure.

### 2.5 Blind variation and selective retention (Campbell 1960; Simonton)

- **The model.** Campbell argued that all genuine increases in knowledge need a
  mechanism for producing variants without foresight of their success, plus a
  process for selecting and keeping the good ones
  ([Campbell 1960](https://doi.org/10.1037/h0040373)). Simonton developed this
  into a full theory of creativity and career productivity.
  ([Simonton 2011](https://doi.org/10.1037/a0022912))
- **Supporting evidence.** The best-known support is the *equal-odds rule*:
  across a career, the proportion of a creator's works that become hits is
  roughly constant. Prolific creators produce more hits and more flops, as a
  variation-selection process would predict.
  ([Simonton 1997](https://doi.org/10.1037/0033-295X.104.1.66))
- **Contested.** Simonton himself acknowledges that critics may outnumber
  proponents. Gabora, Sternberg, Weisberg and others argue that expert idea
  generation is heavily guided ("sighted"), not blind. Simonton's later
  formulation treats "blindness" as a matter of degree.

### 2.6 Analogy and conceptual blending

- **Structure mapping.** Gentner's structure-mapping theory holds that analogy
  maps *relational* structure from a source domain to a target, not surface
  features ([Gentner 1983](https://doi.org/10.1207/s15516709cog0702_3)).
- **Analogies are rarely used spontaneously.** In Gick & Holyoak's radiation
  problem studies, people who had just read an analogous story about attacking a
  fortress from many sides mostly failed to apply it until given a hint.
  Spontaneous transfer was low and hint-driven transfer high.
  ([Gick & Holyoak 1980](https://deepblue.lib.umich.edu/handle/2027.42/23210))
  Comparing two analogues helped people abstract the shared schema (Gick &
  Holyoak 1983).
- **In real labs.** Dunbar's "in vivo" observations of molecular biology labs
  found frequent analogising, mostly to nearby domains, with distant analogies
  used more to explain than to discover (Dunbar 1997, in *Creative Thought*, APA).
  This is observational work from a small number of labs.
- **Conceptual blending.** Fauconnier & Turner (*The Way We Think*, 2002) propose
  that new meaning arises by projecting selected structure from two input mental
  spaces into a blended space with emergent structure. The framework is
  influential in linguistics but is mostly descriptive and has little direct
  experimental testing.

## 3. Neuroscience

### 3.1 No "creative region", and not a right-brain trait

- **Major review.** Dietrich & Kanso (2010) reviewed 72 EEG, ERP and
  neuroimaging experiments. Divergent thinking produced "highly variegated"
  results with no reliable change beyond diffuse prefrontal activation. They
  concluded that creativity has to be split into specific subprocesses before it
  can be localised.
  ([Dietrich & Kanso 2010](https://pubmed.ncbi.nlm.nih.gov/20804237/))
- **Lateralisation is weak at best.** A vote-counting meta-analysis found
  relative right-hemisphere dominance during creative thinking
  ([Mihov et al. 2010](https://www.dare.uva.nl/id/3e074e9f-2653-4e99-9a5c-6b46fdb8a525)),
  but later imaging argues both hemispheres contribute. A resting-state study of
  over 1,000 people found no evidence of "left-brained" or "right-brained"
  individuals ([Nielsen et al. 2013](https://doi.org/10.1371/journal.pone.0071275)).
  The defensible claim is narrow: some right-hemisphere regions support coarse
  semantic coding and insight (§3.3). It is not that creative people are "right-brained".

### 3.2 Default, executive and salience network coupling

- **The review.** Beaty, Benedek, Silvia & Schacter (2016) propose that the
  *default mode network* (DMN: medial prefrontal cortex, posterior cingulate,
  angular gyrus, medial temporal lobe) generates candidate ideas from long-term
  memory. The *executive control network* (ECN: dorsolateral prefrontal and
  posterior parietal cortex) constrains them toward the task goal. These networks
  are usually anticorrelated but cooperate during creative thinking.
  ([Beaty et al. 2016](https://pmc.ncbi.nlm.nih.gov/articles/PMC4724474/))
- **Prediction study.** In 163 participants, a whole-brain connectivity pattern
  linking default, salience and executive regions predicted the originality of
  individuals' AUT ideas. It did so out of sample, and generalised to three
  independent datasets.
  ([Beaty et al. 2018](https://pmc.ncbi.nlm.nih.gov/articles/PMC5798342/))
  This is among the most rigorous results in the field. It is still
  correlational and explains modest variance.
- **Generation and evaluation can be separated.** Ellamil et al. (2012) had
  participants alternate between generating and evaluating book-cover designs in
  the scanner. Generation was associated with medial temporal lobe activity.
  Evaluation co-recruited executive and default regions, "a unique configuration"
  not usually seen together.
  ([Ellamil et al. 2012](https://pubmed.ncbi.nlm.nih.gov/21854855/))
- **Causal evidence.** Shofty et al. (2022) electrically stimulated default
  network nodes in awake neurosurgical patients doing the AUT. Stimulation
  reduced the number of ideas but not their originality, and stimulating control
  sites had no effect.
  ([Shofty et al. 2022](https://pmc.ncbi.nlm.nih.gov/articles/PMC9095481/))
  A later study by the same approach (Bartoli et al. 2024, *Brain*) reported the
  reverse pattern, with originality reduced and fluency spared. Samples are small
  (neurosurgical patients), but the DMN's involvement now has causal support.

### 3.3 Insight: the neural "aha"

- **The signature.** Jung-Beeman et al. (2004) used compound remote associate
  problems and asked participants to report whether each solution came with
  insight. Two findings stood out:
  - fMRI showed the right anterior superior temporal gyrus (aSTG) was more active
    for insight than non-insight solutions.
  - EEG showed a gamma-band burst over the same area about 0.3 s before an
    insight solution. It was preceded by an alpha increase over right posterior
    (parieto-occipital) cortex about 1.5 s earlier, which the authors read as
    gating visual input so a weakly active solution can surface.
  ([Jung-Beeman et al. 2004](https://pmc.ncbi.nlm.nih.gov/articles/PMC387268/))
- **Proposed mechanism.** The right hemisphere's "coarse semantic coding" keeps
  distant associates weakly active. When one wins, it crosses into awareness
  suddenly ([Kounios & Beeman 2014](https://doi.org/10.1146/annurev-psych-010213-115154)).
  Brain state *before* the problem appears also predicts insight versus analytic
  solving (Kounios et al. 2006, "The prepared mind", *Psychological Science*).
- **Insight answers tend to be correct.** Across four experiments, solutions
  reported as insights were more often correct than analytic ones. Analytic
  solvers made more errors of commission.
  ([Salvi et al. 2016](https://pmc.ncbi.nlm.nih.gov/articles/PMC5035115/))
  Insight versus analysis is self-classified, a known limitation.
- **Alpha and internal attention.** More broadly, increased EEG alpha power
  during idea generation is one of the most replicated neural findings in
  creativity research. Fink & Benedek interpret it as internally directed
  attention that shields the process from external input.
  ([Fink & Benedek 2014](https://pmc.ncbi.nlm.nih.gov/articles/PMC4020761/))

### 3.4 Memory and episodic simulation

- **Constructive episodic simulation.** Schacter & Addis argue that episodic
  memory is constructive so that we can recombine past details into simulations
  of possible futures, using the same core network (largely the DMN and
  hippocampus).
  ([Schacter & Addis 2007](https://doi.org/10.1098/rstb.2007.2087))
- **Experimental evidence.** A brief "episodic specificity induction" (training
  people to recall the concrete details of an experience) increased AUT
  performance but not convergent performance. Experiment 2 replicated it with a
  different control.
  ([Madore, Addis & Schacter 2015](https://pmc.ncbi.nlm.nih.gov/articles/PMC4567456/))
  A commentary notes the boost was in fluency and flexibility, not originality,
  so the effect may be on retrieval volume rather than quality.
- **Implication.** Creative generation looks partly like memory search plus
  recombination. That fits Mednick, Geneplore and the DMN account.

### 3.5 Dopamine and latent inhibition

- **Dopamine.** Boot et al. (2017) review gene, pharmacology and clinical
  evidence. They propose that striatal dopamine supports *flexibility* and
  prefrontal dopamine supports *persistence*, with intermediate levels best
  (an inverted U).
  ([Boot et al. 2017](https://pubmed.ncbi.nlm.nih.gov/28419830/))
  Much of the underlying candidate-gene evidence comes from small samples, an
  approach that has a poor replication record across psychology.
- **Latent inhibition.** Low latent inhibition (less filtering of
  previously-irrelevant stimuli) was associated with higher creative achievement
  in two high-IQ student samples. The authors suggest high IQ lets people use the
  extra input rather than be overwhelmed by it.
  ([Carson, Peterson & Higgins 2003](https://pubmed.ncbi.nlm.nih.gov/14498785/))
  The samples were small and the finding has not been robustly replicated; treat
  it as suggestive.
- **Psychopathology.** In Swedish total-population registries, creative
  professions were associated with bipolar disorder, and writers with several
  disorders ([Kyaga et al. 2013](https://doi.org/10.1016/j.jpsychires.2012.09.010)).
  Polygenic risk scores for schizophrenia and bipolar disorder predicted
  membership in creative professions or arts societies in 86,292 Icelanders,
  replicated in Dutch and Swedish samples. The variance explained was at most
  about 0.25%.
  ([Power et al. 2015](https://pubmed.ncbi.nlm.nih.gov/26053403/))
  These links are real but tiny and use occupation as a proxy for creativity.

### 3.6 Hypofrontality: does less control help?

- **The hypothesis.** Dietrich (2004) proposed that spontaneous creative modes
  involve transient down-regulation of prefrontal control.
  ([Dietrich 2004](https://doi.org/10.3758/BF03196731))
- **Improvisation study.** Professional jazz pianists improvising, compared with
  playing memorised material, showed widespread deactivation of dorsolateral
  prefrontal cortex and activation of medial prefrontal cortex.
  ([Limb & Braun 2008](https://pmc.ncbi.nlm.nih.gov/articles/PMC2244806/))
  The sample was 6 musicians.
- **Stimulation study.** Inhibitory (cathodal) tDCS over *left* prefrontal cortex
  improved the generation of uncommon object uses but not common ones.
  ([Chrysikou et al. 2013](https://pmc.ncbi.nlm.nih.gov/articles/PMC3719984/))
  tDCS effects in general replicate poorly.
- **Reconciliation.** Hypofrontality conflicts on its face with the
  DMN-ECN coupling account, where executive control *helps*. The usual answer is
  that it depends on task and phase. Relaxing control may help early generation
  and well-practised improvisation. Control is needed to escape obvious ideas
  (§4.3) and to evaluate them.

## 4. Process over time

### 4.1 Incubation

- **The idea.** Wallas (*The Art of Thought*, 1926) proposed the stages
  preparation, incubation, illumination and verification.
- **Meta-analysis.** Sio & Ormerod (2009) found a reliable positive incubation
  effect, with three moderators:
  - **Task type.** Divergent thinking tasks benefit more than linguistic or
    visual insight problems.
  - **Preparation.** Longer preparation before the break gives a larger effect.
  - **Break activity.** A low-demand task during the break beats rest for
    linguistic insight problems, and a high-demand task shrinks the effect.
  ([Sio & Ormerod 2009](https://pubmed.ncbi.nlm.nih.gov/19210055/))
- **Mechanisms (debated).**
  - **Forgetting fixation.** Time lets misleading, primed wrong answers decay
    ([Smith & Blankenship 1991](https://www.jstor.org/stable/1422851)).
  - **Unconscious spreading activation.** Activation keeps spreading through
    memory while attention is elsewhere.
  - **Opportunistic assimilation.** Cues met in the environment during the break
    trigger the answer.
  The evidence does not single out one of these.

### 4.2 Mind-wandering (a replication failure)

- **The original finding.** Baird et al. (2012) reported that an undemanding task
  during incubation, which increased mind wandering, improved AUT performance on
  repeated items compared with a demanding task, rest or no break.
  ([Baird et al. 2012](https://pubmed.ncbi.nlm.nih.gov/22941876/))
- **Replications failed.** Several later studies using similar or identical
  designs found no benefit of the undemanding condition and no link between mind
  wandering and post-incubation creativity. These include Smeekens & Kane 2016,
  Steindorf et al. 2021, Murray et al. (including a two-study N = 443 report) and
  Yamaoka & Yukawa. The replication record is summarised in
  [this PMC article](https://pmc.ncbi.nlm.nih.gov/articles/PMC9053813/), which
  reviews the replication record (the individual replications were seen only as
  cited there, not read directly).
  Treat "mind wandering boosts creativity" as **not established**.

### 4.3 Sleep

- **Number Reduction Task.** More than twice as many participants discovered a
  hidden shortcut rule after a night of sleep as after equivalent time awake.
  ([Wagner et al. 2004](https://doi.org/10.1038/nature02223))
  Some later studies with other problem types found no sleep effect.
- **REM naps.** A nap containing REM sleep improved RAT performance on items
  primed before the nap, compared with quiet rest or non-REM naps. The authors
  attribute it to integrating unassociated information, not better memory for
  the primes. ([Cai et al. 2009](https://pmc.ncbi.nlm.nih.gov/articles/PMC2700890/))
  Groups were small.
- **Sleep onset.** Spending about 15 seconds or more in N1 (light sleep onset)
  during a rest break roughly tripled the chance of later discovering the Number
  Reduction Task shortcut. The benefit disappeared if participants went into
  deeper N2 sleep.
  ([Lacaux et al. 2021](https://pmc.ncbi.nlm.nih.gov/articles/PMC8654287/);
  N = 103)
- **Assessment.** The evidence is consistent with sleep helping memory
  restructuring. It is concentrated on a few tasks with modest samples.

### 4.4 The serial-order effect

- **The effect.** In divergent thinking tasks, ideas get more original over time.
  Early responses are common, retrieved along the path of least resistance, and
  later responses are rarer.
- **Executive reading.** Beaty & Silvia (2012) found that people higher in fluid
  intelligence showed a *weaker* serial-order effect, producing original ideas
  sooner. They argue that executive strategies (blocking obvious answers,
  switching categories) let people bypass the associative default rather than
  wait it out.
  ([Beaty & Silvia 2012](https://beatylab.la.psu.edu/files/2020/08/2012_Beaty_PACA.pdf))
  Practical implication: the first ideas are rarely the best.

## 5. Knowledge, expertise and fixation

- **The 10-year rule.** Hayes (1989, "Cognitive processes in creativity", in
  *Handbook of Creativity*) found that almost no classical composer produced a
  masterwork before about 10 years of preparation; the few exceptions came at
  years 8–9. The rule is an average with wide variation. Simonton found the most
  eminent composers reached mastery *faster* than average, so the 10 years are
  not simply time served.
- **Knowledge as raw material.** Every associative, analogical and
  episodic-recombination account needs a stock of material to recombine, so
  domain knowledge is a precondition.
- **Too much familiarity: design fixation.** Jansson & Smith (1991) showed design
  students, and in one study professional engineers, an example solution (for
  instance a bike rack or a spill-proof cup). Those who saw it copied its
  features, flaws included, even when told not to.
  ([Jansson & Smith 1991](https://doi.org/10.1016/0142-694X(91)90003-F))
- **Fixation in problem solving.** Misleading primes block remote associate
  solutions, and incubation helps partly by letting fixation fade (Smith &
  Blankenship 1991, §4.1).
- **Net picture.** Knowledge enables recombination, but strongly activated recent
  or typical exemplars capture generation (Ward 1994; Jansson & Smith 1991).
  Creativity needs both depth of knowledge and ways to escape its defaults.

## 6. Individual differences

- **Openness to experience.** Feist's (1998) meta-analysis found openness the
  largest and most consistent personality difference between creative and less
  creative scientists and artists. Conscientiousness was positive for scientists
  and negative for artists.
  ([Feist 1998](https://doi.org/10.1207/s15327957pspr0204_5))
- **Intelligence.**
  - **Divergent thinking.** A three-level meta-analysis (112 studies,
    N = 34,610) found r = .25, up from Kim's (2005) r ≈ .17. The facet of
    intelligence (g, fluid or crystallised) made no difference.
    ([Gerwig et al. 2021](https://www.mdpi.com/2079-3200/9/2/23))
  - **Creative achievement.** The correlation is r = .16, stronger in science
    than in the arts.
    ([Karwowski et al. 2021](https://www.mdpi.com/2079-3200/9/2/28))
  - **The threshold hypothesis** (intelligence matters only up to IQ ~120) has
    mixed support.
- **The dual pathway model.** Originality can come from *cognitive flexibility*
  (switching among many categories and approaches) or *persistence* (systematic,
  effortful, deep exploration within few categories). States and traits affect
  creativity through one or both routes. For example:
  - Activating positive moods raise flexibility.
  - Activating negative moods raise persistence.
  ([Nijstad, De Dreu, Rietzschel & Baas 2010](https://doi.org/10.1080/10463281003765323))
  This maps neatly onto Boot et al.'s dopamine account (§3.5).
- **Training.** Creativity training works on average:
  - Scott, Leritz & Mumford (2004) report an overall effect of roughly d ≈ 0.6
    across 70 studies, with the largest effects on divergent thinking.
    ([Scott et al. 2004](https://doi.org/10.1080/10400410409534549))
  - A 2024 meta-analysis found 0.53 SD before correcting for publication bias,
    and warned that earlier reviews ignored bias and study quality.
    ([Sio & Lortie-Forgues 2024](https://eprints.whiterose.ac.uk/209749/))

## 7. Social and cultural factors

- **Recombination across domains.** Across 17.9 million papers, the highest-impact
  work combined mostly highly conventional pairings of prior literature with an
  "intrusion" of atypical pairings. Such papers were about twice as likely to be
  hits, and teams were more likely than solo authors to make these combinations.
  ([Uzzi et al. 2013](https://doi.org/10.1126/science.1240474))
  This is the population-level version of Mednick and Ward: novelty works best
  on a conventional base.
- **Team size.** Across more than 65 million papers, patents and software
  projects, small teams tended to disrupt fields while large teams tended to
  develop existing ideas.
  ([Wu, Wang & Evans 2019](https://www.nature.com/articles/s41586-019-0941-9))
- **Brainstorming groups.** Real interacting groups produce fewer ideas than
  "nominal" groups of the same number of people working alone. The main cause is
  *production blocking*: only one person can talk at a time, and waiting
  disrupts idea generation.
  ([Diehl & Stroebe 1987](https://doi.org/10.1037/0022-3514.53.3.497))
  Collaboration helps more at combining and selecting ideas than at raw
  generation.
- **Rewards and environment.** The idea that rewards always kill intrinsic
  creativity is too strong. A meta-analysis found reward effects depend on
  moderators, including whether the reward is contingent on creative
  performance, the task and the choice given.
  ([Byron & Khazanchi 2012](https://doi.org/10.1037/a0027652);
  moderator details not verified here beyond the abstract-level description.)

## 8. What is well established, and what is weak or contested

### Well established (replicated, converging methods)

- **Definition.** Novelty plus appropriateness is the standard definition.
- **Generation and evaluation are separable phases.** Creative output depends on
  both.
- **Ideas are built from existing knowledge.** They are biased toward typical
  exemplars (structured imagination). Examples cause fixation.
- **Serial-order effect.** Later ideas are more original in idea-generation tasks.
- **Incubation.** It helps on average, especially for divergent tasks and after
  preparation (meta-analytic).
- **Insight phenomenology.** Insight is a distinct, reportable experience with a
  reproducible EEG/fMRI signature in verbal insight tasks.
- **Alpha.** EEG alpha increases during idea generation, consistent with
  internally directed attention.
- **Openness.** It is the most reliable personality correlate.
- **Intelligence.** It is positively but modestly related to divergent thinking
  and achievement.
- **Brainstorming groups.** Interacting groups generate fewer ideas than nominal
  groups.
- **No single creative region or hemisphere.**

### Moderately supported (good evidence, open questions)

- **DMN–ECN–salience coupling.** Strong predictive modelling; causal evidence is
  new, small-sample and somewhat inconsistent.
- **Episodic memory contributes to divergent thinking.** Strongest for fluency.
- **Sleep, especially N1 and REM, aids restructuring.** Promising but small
  samples and few tasks.
- **Dual pathway model.** Good experimental support from the authors' group;
  wider independent testing is limited.
- **Atypical combinations and team size.** Large datasets, but bibliometric and
  correlational.

### Weak, contested or failed to replicate

- **Mind wandering as the engine of incubation.** Baird et al. (2012) failed
  multiple direct and conceptual replications.
- **"Right-brain" creativity.** A popular myth; the lab data support at most
  task-specific right-hemisphere contributions to insight.
- **Hypofrontality.** Rests on small imaging samples and tDCS, which replicates
  poorly. It conflicts with the evidence that control aids originality.
- **Dopamine candidate-gene and latent-inhibition findings.** Small samples, and
  the methods have weak replication records.
- **Creativity–psychopathology link.** Statistically real in registries and
  genetics, but effect sizes are tiny and creativity is measured by occupation.
- **Mednick's flat-hierarchy claim.** Not supported as stated (Benedek &
  Neubauer 2013), though network-structure versions look better.
- **BVSR as a general theory.** Influential, but many argue expert generation is
  not "blind".
- **Measurement problems.**
  - **Fluency confound.** Divergent thinking originality scores are confounded
    with fluency: more ideas mean more chances at a rare one. Silvia et al.
    (2008) proposed subjective "top-two" scoring as a fix, which is itself
    debated.
    ([Silvia et al. 2008](https://doi.org/10.1037/1931-3896.2.2.68))
  - **Different constructs.** Lab tasks (AUT, RAT, insight puzzles) correlate
    only modestly with real-world achievement and with each other.
  - **Small effects.** Many neuroimaging creativity studies have small samples,
    so reported effect sizes are likely inflated.
  - **Training.** Effects shrink once publication bias is considered (Sio &
    Lortie-Forgues 2024).

## 9. A synthesis: how a novel, useful idea gets made

Putting the evidence together, the best-supported account runs as follows:

1. **Preparation.** A person builds deep domain knowledge and works the problem,
   which primes relevant memory (10-year rule; incubation needs preparation).
2. **Generation.** The person retrieves and recombines stored knowledge,
   including episodic details, semantic associates and analogical structure.
   This draws on the default network and medial temporal lobe. The first
   retrievals follow the path of least resistance to typical exemplars.
3. **Escaping defaults.** Executive control suppresses obvious answers, switches
   categories (flexibility) or digs deeper within one (persistence). The
   salience network toggles between generation and control. This is why later
   ideas are more original and why more intelligent people get there faster.
4. **Restructuring without effort.** Breaks, light sleep and REM can loosen
   fixation and let weak, distant associations win. When one does, it can
   surface suddenly as insight (right aSTG gamma burst after posterior alpha
   gating).
5. **Evaluation and selection.** Default and executive regions jointly judge
   candidates against goals; most are discarded (selective retention).
6. **Social amplification.** Ideas that combine a conventional base with a few
   atypical elements, often from small teams or cross-domain contact, are the
   ones that most often succeed.

---

## References

- Amabile, T. M. (1982). Social psychology of creativity: A consensual assessment technique. *JPSP*, 43(5), 997–1013. https://doi.org/10.1037/0022-3514.43.5.997
- Baird, B., Smallwood, J., Mrazek, M. D., Kam, J. W. Y., Franklin, M. S., & Schooler, J. W. (2012). Inspired by distraction: Mind wandering facilitates creative incubation. *Psychological Science*, 23(10), 1117–1122. https://pubmed.ncbi.nlm.nih.gov/22941876/
- Beaty, R. E., & Silvia, P. J. (2012). Why do ideas get more creative across time? An executive interpretation of the serial order effect in divergent thinking tasks. *Psychology of Aesthetics, Creativity, and the Arts*, 6(4), 309–319. https://beatylab.la.psu.edu/files/2020/08/2012_Beaty_PACA.pdf
- Beaty, R. E., Benedek, M., Silvia, P. J., & Schacter, D. L. (2016). Creative cognition and brain network dynamics. *Trends in Cognitive Sciences*, 20(2), 87–95. https://pmc.ncbi.nlm.nih.gov/articles/PMC4724474/
- Beaty, R. E., et al. (2018). Robust prediction of individual creative ability from brain functional connectivity. *PNAS*, 115(5), 1087–1092. https://pmc.ncbi.nlm.nih.gov/articles/PMC5798342/
- Benedek, M., & Neubauer, A. C. (2013). Revisiting Mednick's model on creativity-related differences in associative hierarchies. *Journal of Creative Behavior*, 47(4), 273–289. https://pmc.ncbi.nlm.nih.gov/articles/PMC3924568/
- Boot, N., Baas, M., van Gaal, S., Cools, R., & De Dreu, C. K. W. (2017). Creative cognition and dopaminergic modulation of fronto-striatal networks. *Neuroscience & Biobehavioral Reviews*, 78, 13–23. https://pubmed.ncbi.nlm.nih.gov/28419830/
- Byron, K., & Khazanchi, S. (2012). Rewards and creative performance: A meta-analytic test of theoretically derived hypotheses. *Psychological Bulletin*, 138(4), 809–830. https://doi.org/10.1037/a0027652
- Cai, D. J., Mednick, S. A., Harrison, E. M., Kanady, J. C., & Mednick, S. C. (2009). REM, not incubation, improves creativity by priming associative networks. *PNAS*, 106(25), 10130–10134. https://pmc.ncbi.nlm.nih.gov/articles/PMC2700890/
- Campbell, D. T. (1960). Blind variation and selective retention in creative thought as in other knowledge processes. *Psychological Review*, 67(6), 380–400. https://doi.org/10.1037/h0040373
- Carson, S. H., Peterson, J. B., & Higgins, D. M. (2003). Decreased latent inhibition is associated with increased creative achievement in high-functioning individuals. *JPSP*, 85(3), 499–506. https://pubmed.ncbi.nlm.nih.gov/14498785/
- Chrysikou, E. G., et al. (2013). Noninvasive transcranial direct current stimulation over the left prefrontal cortex facilitates cognitive flexibility in tool use. *Cognitive Neuroscience*, 4(2), 81–89. https://pmc.ncbi.nlm.nih.gov/articles/PMC3719984/
- Diehl, M., & Stroebe, W. (1987). Productivity loss in brainstorming groups: Toward the solution of a riddle. *JPSP*, 53(3), 497–509. https://doi.org/10.1037/0022-3514.53.3.497
- Dietrich, A. (2004). The cognitive neuroscience of creativity. *Psychonomic Bulletin & Review*, 11(6), 1011–1026. https://doi.org/10.3758/BF03196731
- Dietrich, A., & Kanso, R. (2010). A review of EEG, ERP, and neuroimaging studies of creativity and insight. *Psychological Bulletin*, 136(5), 822–848. https://pubmed.ncbi.nlm.nih.gov/20804237/
- Dunbar, K. (1997). How scientists think: On-line creativity and conceptual change in science. In T. B. Ward, S. M. Smith, & J. Vaid (Eds.), *Creative Thought*. APA.
- Ellamil, M., Dobson, C., Beeman, M., & Christoff, K. (2012). Evaluative and generative modes of thought during the creative process. *NeuroImage*, 59(2), 1783–1794. https://pubmed.ncbi.nlm.nih.gov/21854855/
- Fauconnier, G., & Turner, M. (2002). *The Way We Think: Conceptual Blending and the Mind's Hidden Complexities*. Basic Books.
- Feist, G. J. (1998). A meta-analysis of personality in scientific and artistic creativity. *Personality and Social Psychology Review*, 2(4), 290–309. https://doi.org/10.1207/s15327957pspr0204_5
- Fink, A., & Benedek, M. (2014). EEG alpha power and creative ideation. *Neuroscience & Biobehavioral Reviews*, 44, 111–123. https://pmc.ncbi.nlm.nih.gov/articles/PMC4020761/
- Finke, R. A., Ward, T. B., & Smith, S. M. (1992). *Creative Cognition: Theory, Research, and Applications*. MIT Press.
- Gentner, D. (1983). Structure-mapping: A theoretical framework for analogy. *Cognitive Science*, 7(2), 155–170. https://doi.org/10.1207/s15516709cog0702_3
- Gerwig, A., et al. (2021). The relationship between intelligence and divergent thinking: A meta-analytic update. *Journal of Intelligence*, 9(2), 23. https://www.mdpi.com/2079-3200/9/2/23
- Gick, M. L., & Holyoak, K. J. (1980). Analogical problem solving. *Cognitive Psychology*, 12, 306–355. https://deepblue.lib.umich.edu/handle/2027.42/23210
- Guilford, J. P. (1950). Creativity. *American Psychologist*, 5(9), 444–454. https://doi.org/10.1037/h0063487
- Hayes, J. R. (1989). Cognitive processes in creativity. In J. A. Glover, R. R. Ronning, & C. R. Reynolds (Eds.), *Handbook of Creativity* (pp. 135–145). Plenum.
- Jansson, D. G., & Smith, S. M. (1991). Design fixation. *Design Studies*, 12(1), 3–11. https://doi.org/10.1016/0142-694X(91)90003-F
- Jung-Beeman, M., et al. (2004). Neural activity when people solve verbal problems with insight. *PLoS Biology*, 2(4), e97. https://pmc.ncbi.nlm.nih.gov/articles/PMC387268/
- Karwowski, M., et al. (2021). How is intelligence test performance associated with creative achievement? A meta-analysis. *Journal of Intelligence*, 9(2), 28. https://www.mdpi.com/2079-3200/9/2/28
- Kenett, Y. N., Anaki, D., & Faust, M. (2014). Investigating the structure of semantic networks in low and high creative persons. *Frontiers in Human Neuroscience*, 8, 407. https://pmc.ncbi.nlm.nih.gov/articles/PMC4051268/
- Kounios, J., & Beeman, M. (2014). The cognitive neuroscience of insight. *Annual Review of Psychology*, 65, 71–93. https://doi.org/10.1146/annurev-psych-010213-115154
- Kounios, J., et al. (2006). The prepared mind: Neural activity prior to problem presentation predicts subsequent solution by sudden insight. *Psychological Science*, 17(10), 882–890.
- Kyaga, S., et al. (2013). Mental illness, suicide and creativity: 40-year prospective total population study. *Journal of Psychiatric Research*, 47(1), 83–90. https://doi.org/10.1016/j.jpsychires.2012.09.010
- Lacaux, C., et al. (2021). Sleep onset is a creative sweet spot. *Science Advances*, 7(50), eabj5866. https://pmc.ncbi.nlm.nih.gov/articles/PMC8654287/
- Limb, C. J., & Braun, A. R. (2008). Neural substrates of spontaneous musical performance: An fMRI study of jazz improvisation. *PLoS ONE*, 3(2), e1679. https://pmc.ncbi.nlm.nih.gov/articles/PMC2244806/
- Madore, K. P., Addis, D. R., & Schacter, D. L. (2015). Creativity and memory: Effects of an episodic-specificity induction on divergent thinking. *Psychological Science*, 26(9), 1461–1468. https://pmc.ncbi.nlm.nih.gov/articles/PMC4567456/
- Mednick, S. A. (1962). The associative basis of the creative process. *Psychological Review*, 69(3), 220–232. https://doi.org/10.1037/h0048850
- Mihov, K. M., Denzler, M., & Förster, J. (2010). Hemispheric specialization and creative thinking: A meta-analytic review of lateralization of creativity. *Brain and Cognition*, 72(3), 442–448. https://www.dare.uva.nl/id/3e074e9f-2653-4e99-9a5c-6b46fdb8a525
- Nielsen, J. A., Zielinski, B. A., Ferguson, M. A., Lainhart, J. E., & Anderson, J. S. (2013). An evaluation of the left-brain vs. right-brain hypothesis with resting state functional connectivity MRI. *PLoS ONE*, 8(8), e71275. https://doi.org/10.1371/journal.pone.0071275
- Nijstad, B. A., De Dreu, C. K. W., Rietzschel, E. F., & Baas, M. (2010). The dual pathway to creativity model. *European Review of Social Psychology*, 21(1), 34–77. https://doi.org/10.1080/10463281003765323
- Power, R. A., et al. (2015). Polygenic risk scores for schizophrenia and bipolar disorder predict creativity. *Nature Neuroscience*, 18(7), 953–955. https://pubmed.ncbi.nlm.nih.gov/26053403/
- Runco, M. A., & Jaeger, G. J. (2012). The standard definition of creativity. *Creativity Research Journal*, 24(1), 92–96. https://doi.org/10.1080/10400419.2012.650092
- Salvi, C., Bricolo, E., Kounios, J., Bowden, E., & Beeman, M. (2016). Insight solutions are correct more often than analytic solutions. *Thinking & Reasoning*, 22(4), 443–460. https://pmc.ncbi.nlm.nih.gov/articles/PMC5035115/
- Schacter, D. L., & Addis, D. R. (2007). The cognitive neuroscience of constructive memory: Remembering the past and imagining the future. *Phil. Trans. R. Soc. B*, 362, 773–786. https://doi.org/10.1098/rstb.2007.2087
- Scott, G., Leritz, L. E., & Mumford, M. D. (2004). The effectiveness of creativity training: A quantitative review. *Creativity Research Journal*, 16(4), 361–388. https://doi.org/10.1080/10400410409534549
- Shofty, B., et al. (2022). The default network is causally linked to creative thinking. *Molecular Psychiatry*, 27, 1848–1854. https://pmc.ncbi.nlm.nih.gov/articles/PMC9095481/
- Silvia, P. J., et al. (2008). Assessing creativity with divergent thinking tasks: Exploring the reliability and validity of new subjective scoring methods. *Psychology of Aesthetics, Creativity, and the Arts*, 2(2), 68–85. https://doi.org/10.1037/1931-3896.2.2.68
- Simonton, D. K. (1997). Creative productivity: A predictive and explanatory model of career trajectories and landmarks. *Psychological Review*, 104(1), 66–89. https://doi.org/10.1037/0033-295X.104.1.66
- Simonton, D. K. (2011). Creativity and discovery as blind variation: Campbell's (1960) BVSR model after the half-century mark. *Review of General Psychology*, 15(2), 158–174. https://doi.org/10.1037/a0022912
- Sio, U. N., & Lortie-Forgues, H. (2024). The impact of creativity training on creative performance: A meta-analytic review and critical evaluation of 5 decades of creativity training studies. *Psychological Bulletin*. https://eprints.whiterose.ac.uk/209749/
- Sio, U. N., & Ormerod, T. C. (2009). Does incubation enhance problem solving? A meta-analytic review. *Psychological Bulletin*, 135(1), 94–120. https://pubmed.ncbi.nlm.nih.gov/19210055/
- Smith, S. M., & Blankenship, S. E. (1991). Incubation and the persistence of fixation in problem solving. *American Journal of Psychology*, 104(1), 61–87. https://www.jstor.org/stable/1422851
- Stein, M. I. (1953). Creativity and culture. *Journal of Psychology*, 36, 311–322.
- Uzzi, B., Mukherjee, S., Stringer, M., & Jones, B. (2013). Atypical combinations and scientific impact. *Science*, 342(6157), 468–472. https://doi.org/10.1126/science.1240474
- Wagner, U., Gais, S., Haider, H., Verleger, R., & Born, J. (2004). Sleep inspires insight. *Nature*, 427, 352–355. https://doi.org/10.1038/nature02223
- Wallas, G. (1926). *The Art of Thought*. Harcourt Brace.
- Ward, T. B. (1994). Structured imagination: The role of category structure in exemplar generation. *Cognitive Psychology*, 27(1), 1–40. https://doi.org/10.1006/cogp.1994.1010
- Wu, L., Wang, D., & Evans, J. A. (2019). Large teams develop and small teams disrupt science and technology. *Nature*, 566, 378–382. https://www.nature.com/articles/s41586-019-0941-9
- Replication record for Baird et al. (2012), summarising Smeekens & Kane 2016, Steindorf et al. 2021, Murray et al., and Yamaoka & Yukawa: https://pmc.ncbi.nlm.nih.gov/articles/PMC9053813/
