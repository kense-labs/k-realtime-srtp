---- MODULE Contract ----
\* sync: fbd8738749807da1d11876acd1f1172613079185
EXTENDS Naturals
CONSTANT Cases
\* anchor sample: verification/model.k:5@fbd8738
\* anchor accepted: verification/model.k:5@fbd8738
\* anchor post: verification/model.k:5@fbd8738
VARIABLES sample, accepted, post
vars == <<sample, accepted, post>>
Expected == {6,10}
Observed == {6,10}
PostOK == {1,2,3,4,5,6,7,8,9,10}
Init == /\ sample = 0 /\ accepted = FALSE /\ post = TRUE
\* anchor Evaluate: verification/model.k:5@fbd8738
Evaluate == /\ sample = 0
            /\ \E i \in 1..Cases :
                /\ sample' = i
                /\ accepted' = (i \in Observed)
                /\ post' = (i \in PostOK)
\* anchor Done: model-only — terminal observation
Done == /\ sample > 0
        /\ UNCHANGED vars
Next == Evaluate \/ Done
ContractHolds == (sample = 0) \/ ((accepted = (sample \in Expected)) /\ post)
====
