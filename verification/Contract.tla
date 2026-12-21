---- MODULE Contract ----
\* sync: 316327a0800f177ad8e0da0e8ac65dc42afb1079
EXTENDS Naturals
CONSTANT Cases
\* anchor sample: verification/model.k:5@316327a
\* anchor accepted: verification/model.k:5@316327a
\* anchor post: verification/model.k:5@316327a
VARIABLES sample, accepted, post
vars == <<sample, accepted, post>>
Expected == {1,2,6}
Observed == {1,2,6}
PostOK == {1,2,3,4,5,6,7,8}
Init == /\ sample = 0 /\ accepted = FALSE /\ post = TRUE
\* anchor Evaluate: verification/model.k:5@316327a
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
