breed [ firms firm ]
breed [ labor laborer ]


directed-link-breed [ labor-boosts labor-boost ]
undirected-link-breed [ partnerships partnership ]


globals [
  country-A  country-B  country-C  country-D
  land-A  land-B  land-C  land-D
  wage-A  wage-B  wage-C  wage-D
  cost-of-cap-A  cost-of-cap-B  cost-of-cap-C  cost-of-cap-D

  L-in-A L-in-B L-in-C L-in-D
  F-in-A F-in-B F-in-C F-in-D

  high-wage-land  low-wage-land  mid-wage-lands
  high-cost-of-cap-land  low-cost-of-cap-land  mid-cost-of-cap-lands
  high-sum-land  mid-sum-land low-sum-land

  sum-A  sum-B sum-C sum-D

  wage-diff
  avg-wage-gap
  avg-wage
  avg-cost-of-cap

  avg-wage-history   avg-wage-last-n   avg-cost-of-cap-history   avg-cost-of-cap-last-n
  avg-L-wealth   avg-F-wealth
  partnerships-plot
]

turtles-own [ my-wage my-cap-cost L-move? F-move? partnership? wealth
  seek-low-wage? seek-low-cap-cost?  ]


partnerships-own [ genesis-tick ]




to setup
  ca
  reset-ticks

  build-map
  make-agents
  count-agents
  set-turtle-vars




end



to go
  count-agents
  set-turtle-vars ;; *** must come again after links formed

  adjust-wages
  adjust-cap-costs
  set-rankings
  manage-links
  decide-move?

  move-for-gain
  manage-links

  firms-link-to-laborer
  form-partnerships

  set-turtle-vars



  labor-cycle
  ;;  color-turtles
  tick
end



to build-map

  ;; This creates the territories representing different countries and starts eaach one with
  ;; a local wage and cost of capital that is random around 30.

  set wage-A random 30 + 30
  set wage-B random 30 + 30
  set wage-C random 30 + 30
  set wage-D random 30 + 30

  set cost-of-cap-A random 30 + 30
  set cost-of-cap-B random 30 + 30
  set cost-of-cap-C random 30 + 30
  set cost-of-cap-D random 30 + 30

  set avg-wage-history []
  set avg-cost-of-cap-history []


  ask patches [ set pcolor blue ]

  ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

  set country-A patches with [pycor > 2 and pxcor < -2 ]
  set land-A patches with [ pycor > 2 and pycor < 11 and pxcor < -2 ]
  ask country-A [ set pcolor lime - 1 ]

  ask patch -8 16 [ set plabel "Country A" ]
  ask patch -8 14 [ set plabel ( word "Wage: " precision wage-A 2 ) ]
  ask patch -8 12 [ set plabel (word "Cost of Capital: " precision cost-of-cap-A 2 ) ]

  ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

  set country-B patches with [pycor > 2 and pxcor > 2 ]
  set land-B patches with [ pycor > 2 and pycor < 11 and pxcor > 2 ]
  ask country-B [ set pcolor brown + 2 ]

  ask patch 12 16 [ set plabel "Country B" ]
  ask patch 12 14 [ set plabel ( word "Wage: " precision wage-B 2 ) ]
  ask patch 12 12 [ set plabel (word "Cost of Capital: " precision cost-of-cap-B 2 ) ]

  ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

  set country-C patches with [pycor < -2 and pxcor < -2 ]
  set land-C patches with [ pycor < -2 and pycor > -11 and pxcor < -2 ]
  ask country-C [ set pcolor brown ]

  ask patch -8 -12 [ set plabel "Country C" ]
  ask patch -8 -14 [ set plabel ( word "Wage: " precision wage-C 2 ) ]
  ask patch -8 -16 [ set plabel (word "Cost of Capital: " precision cost-of-cap-C 2 ) ]

  ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;


  set country-D patches with [pycor < -2 and pxcor > 2 ]
  set land-D patches with [ pycor < -2 and pycor > -11 and pxcor > 2 ]
  ask country-D [ set pcolor green + 1]

  ask patch 12 -12 [ set plabel "Country D" ]
  ask patch 12 -14 [ set plabel ( word "Wage: " precision wage-D 2 ) ]
  ask patch 12 -16 [ set plabel (word "Cost-of-Capital: " precision cost-of-cap-D 2 ) ]

end



to make-agents

  crt 50 [ move-to-empty-any ]

    ask n-of 10 turtles [set breed firms ]
    ask turtles with [ breed != firms ] [ set breed labor ]

  ask firms [
    set color violet
    set size 2
    set shape "factory"  ]

  ask labor [
    set color red
    set shape "person"  ]

  ask turtles [
    set L-move? 0
    set F-move? 0
    set wealth 0
    set my-wage 0
    set my-cap-cost 0
    set partnership? 0
    set seek-low-wage? 0
    set seek-low-cap-cost? 0
  ]

end




to move-to-empty-any
  let all-locations ( patch-set land-A land-B land-C land-D )
  move-to one-of all-locations
  while [any? other turtles-here ] [ move-to one-of all-locations ]

end




to count-agents
  ;; Sets the variable with the amount of each agent type in each country.
  set L-in-A count labor with [member? patch-here land-A]
  set L-in-B count labor with [member? patch-here land-B]
  set L-in-C count labor with [member? patch-here land-C]
  set L-in-D count labor with [member? patch-here land-D]

  set F-in-A count firms with [member? patch-here land-A]
  set F-in-B count firms with [member? patch-here land-B]
  set F-in-C count firms with [member? patch-here land-C]
  set F-in-D count firms with [member? patch-here land-D]

end



to adjust-wages

  ;; Removes zeros for safe devision. (returned to actual values at the end of this function)
  if L-in-A = 0 [ set L-in-A 1 ]
  if L-in-B = 0 [ set L-in-B 1 ]
  if L-in-C = 0 [ set L-in-C 1 ]
  if L-in-D = 0 [ set L-in-D 1 ]

  if F-in-A = 0 [ set F-in-A 1 ]
  if F-in-B = 0 [ set F-in-B 1 ]
  if F-in-C = 0 [ set F-in-C 1 ]
  if F-in-D = 0 [ set F-in-D 1 ]


  ;;let wage-change-factor 0.5

  set wage-A wage-A + ( wage-change-factor * ( ln  ( (firm-influence * 4 * F-in-A) / (L-in-A) )  ))
  set wage-B wage-B + ( wage-change-factor * ( ln  ( (firm-influence * 4 * F-in-B) / (L-in-B) )  ))
  set wage-C wage-C + ( wage-change-factor * ( ln  ( (firm-influence * 4 * F-in-C) / (L-in-C) )  ))
  set wage-D wage-D + ( wage-change-factor * ( ln  ( (firm-influence * 4 * F-in-D) / (L-in-D) )  ))


  ;; Updates the COuntry Variable Postings
  ask patch -8 14 [ set plabel ( word "Wage: " precision wage-A 2 ) ]
  ask patch 12 14 [ set plabel ( word "Wage: " precision wage-B 2 ) ]
  ask patch -8 -14 [ set plabel ( word "Wage: " precision wage-C 2 ) ]
  ask patch 12 -14 [ set plabel ( word "Wage: " precision wage-D 2 ) ]


  ;; Sets a Maximum and Minimum Wage
  if wage-A > 200 [ set wage-A 200 ]
  if wage-B > 200 [ set wage-B 200 ]
  if wage-C > 200 [ set wage-C 200 ]
  if wage-D > 200 [ set wage-D 200 ]

  if wage-A < 3 [ set wage-A 3 ]
  if wage-B < 3 [ set wage-B 3 ]
  if wage-C < 3 [ set wage-C 3 ]
  if wage-D < 3 [ set wage-D 3 ]

  ;; Returns the counts to their actual values
  count-agents
end




to adjust-cap-costs

  ;; Removes zeros for safe devision. (returned to actual values at the end of this function)
  if L-in-A = 0 [ set L-in-A 1 ]
  if L-in-B = 0 [ set L-in-B 1 ]
  if L-in-C = 0 [ set L-in-C 1 ]
  if L-in-D = 0 [ set L-in-D 1 ]

  if F-in-A = 0 [ set F-in-A 1 ]
  if F-in-B = 0 [ set F-in-B 1 ]
  if F-in-C = 0 [ set F-in-C 1 ]
  if F-in-D = 0 [ set F-in-D 1 ]

  let cap-change-factor 1.5  ;; may need to be 1/4 to offset the concentrated benefit of Firms

  set cost-of-cap-A cost-of-cap-A + ( cap-change-factor * ( ln  ( (L-in-A) / (4 * F-in-A) )   ))
  set cost-of-cap-B cost-of-cap-B + ( cap-change-factor * ( ln  ( (L-in-B) / (4 * F-in-B) )   ))
  set cost-of-cap-C cost-of-cap-C + ( cap-change-factor * ( ln  ( (L-in-C) / (4 * F-in-C) )   ))
  set cost-of-cap-D cost-of-cap-D + ( cap-change-factor * ( ln  ( (L-in-D) / (4 * F-in-D) )   ))


  ;; Updates the COuntry Variable Postings
  ask patch -8 12  [ set plabel (word "Cost of Capital: " precision cost-of-cap-A 2 ) ]
  ask patch 12 12  [ set plabel (word "Cost of Capital: " precision cost-of-cap-B 2 ) ]
  ask patch -8 -16 [ set plabel (word "Cost of Capital: " precision cost-of-cap-C 2 ) ]
  ask patch 12 -16 [ set plabel (word "Cost-of-Capital: " precision cost-of-cap-D 2 ) ]


  ;; Sets a Maximum and Minimum Wage
  if cost-of-cap-A > 200 [ set cost-of-cap-A 200 ]
  if cost-of-cap-B > 200 [ set cost-of-cap-B 200 ]
  if cost-of-cap-C > 200 [ set cost-of-cap-C 200 ]
  if cost-of-cap-D > 200 [ set cost-of-cap-D 200 ]

  if cost-of-cap-A < 3 [ set cost-of-cap-A 3 ]
  if cost-of-cap-B < 3 [ set cost-of-cap-B 3 ]
  if cost-of-cap-C < 3 [ set cost-of-cap-C 3 ]
  if cost-of-cap-D < 3 [ set cost-of-cap-D 3 ]



  ;; Returns the counts to their actual values
  count-agents

end






to set-turtle-vars

  ask turtles [
    if member? patch-here land-A [ set my-cap-cost cost-of-cap-A set my-wage wage-A ]
    if member? patch-here land-B [ set my-cap-cost cost-of-cap-B set my-wage wage-B ]
    if member? patch-here land-C [ set my-cap-cost cost-of-cap-C set my-wage wage-C ]
    if member? patch-here land-D [ set my-cap-cost cost-of-cap-D set my-wage wage-D ]]

  ask labor [
    set wealth my-wage
    if firms-benefit-laborer [ if any? my-links [  set wealth wealth * labor-benefit  ]   ]
  ]

  ask firms [
    ifelse any? my-partnerships  [
      let partner nobody
      ifelse ( self = [end1] of my-partnerships ) [ set partner [end2] of one-of my-partnerships ] [ set partner [end1] of one-of my-partnerships  ]

      let lower-wage min ( list my-wage [my-wage] of partner )
      let lower-cap-cost min ( list my-cap-cost [my-cap-cost] of partner )

      set wealth firms-base-wealth - lower-wage - lower-cap-cost ] [set wealth firms-base-wealth - my-wage - my-cap-cost ]

  ]



end




to set-rankings

  set high-wage-land no-patches
  set low-wage-land no-patches


  let max-wage max (list wage-A wage-B wage-C wage-D)

  if wage-A = max-wage [ set high-wage-land (patch-set high-wage-land land-A) ]
  if wage-B = max-wage [ set high-wage-land (patch-set high-wage-land land-B) ]
  if wage-C = max-wage [ set high-wage-land (patch-set high-wage-land land-C) ]
  if wage-D = max-wage [ set high-wage-land (patch-set high-wage-land land-D) ]

  let min-wage min (list wage-A wage-B wage-C wage-D)

  if wage-A = min-wage [ set low-wage-land (patch-set low-wage-land land-A) ]
  if wage-B = min-wage [ set low-wage-land (patch-set low-wage-land land-B) ]
  if wage-C = min-wage [ set low-wage-land (patch-set low-wage-land land-C) ]
  if wage-D = min-wage [ set low-wage-land (patch-set low-wage-land land-D) ]


  set mid-wage-lands no-patches

  if land-A != high-wage-land and land-A != low-wage-land [ set mid-wage-lands (patch-set mid-wage-lands land-A) ]
  if land-B != high-wage-land and land-B != low-wage-land [ set mid-wage-lands (patch-set mid-wage-lands land-B) ]
  if land-C != high-wage-land and land-C != low-wage-land [ set mid-wage-lands (patch-set mid-wage-lands land-C) ]
  if land-D != high-wage-land and land-D != low-wage-land [ set mid-wage-lands (patch-set mid-wage-lands land-D) ]


  ;;;;;;;;;;;;;;;;;;;;;;;
  ;;;;;;;;;;;;;;;;;;;;;;

  set high-cost-of-cap-land no-patches
  set low-cost-of-cap-land no-patches

  let max-capcost max (list cost-of-cap-A cost-of-cap-B cost-of-cap-C cost-of-cap-D)

  if cost-of-cap-A = max-capcost [ set high-cost-of-cap-land (patch-set high-cost-of-cap-land land-A) ]
  if cost-of-cap-B = max-capcost [ set high-cost-of-cap-land (patch-set high-cost-of-cap-land land-B) ]
  if cost-of-cap-C = max-capcost [ set high-cost-of-cap-land (patch-set high-cost-of-cap-land land-C) ]
  if cost-of-cap-D = max-capcost [ set high-cost-of-cap-land (patch-set high-cost-of-cap-land land-D) ]

  let min-capcost min (list cost-of-cap-A cost-of-cap-B cost-of-cap-C cost-of-cap-D)

  if cost-of-cap-A = min-capcost [ set low-cost-of-cap-land (patch-set low-cost-of-cap-land land-A) ]
  if cost-of-cap-B = min-capcost [ set low-cost-of-cap-land (patch-set low-cost-of-cap-land land-B) ]
  if cost-of-cap-C = min-capcost [ set low-cost-of-cap-land (patch-set low-cost-of-cap-land land-C) ]
  if cost-of-cap-D = min-capcost [ set low-cost-of-cap-land (patch-set low-cost-of-cap-land land-D) ]




  set sum-A  (wage-cost-multiplyer * wage-A) + (capital-cost-multiplyer * cost-of-cap-A)
  set sum-B  (wage-cost-multiplyer * wage-B) + (capital-cost-multiplyer * cost-of-cap-B)
  set sum-C  (wage-cost-multiplyer * wage-C) + (capital-cost-multiplyer * cost-of-cap-C)
  set sum-D  (wage-cost-multiplyer * wage-D) + (capital-cost-multiplyer * cost-of-cap-D)


  set high-sum-land no-patches
  set low-sum-land no-patches


  let max-sum max (list sum-A sum-B sum-C sum-D)


  if sum-A = max-sum [ set high-sum-land (patch-set high-sum-land land-A) ]
  if sum-B = max-sum [ set high-sum-land (patch-set high-sum-land land-B) ]
  if sum-C = max-sum [ set high-sum-land (patch-set high-sum-land land-C) ]
  if sum-D = max-sum [ set high-sum-land (patch-set high-sum-land land-D) ]

  let min-sum min (list sum-A sum-B sum-C sum-D)

  if sum-A = min-sum [ set low-sum-land (patch-set low-sum-land land-A) ]
  if sum-B = min-sum [ set low-sum-land (patch-set low-sum-land land-B) ]
  if sum-C = min-sum [ set low-sum-land (patch-set low-sum-land land-C) ]
  if sum-D = min-sum [ set low-sum-land (patch-set low-sum-land land-D) ]



  set avg-wage-gap (  ( abs (wage-A - wage-B) ) + ( abs (wage-A - wage-C) ) + ( abs (wage-A - wage-D) ) + ( abs (wage-B - wage-C) ) + ( abs (wage-B - wage-D) ) + ( abs (wage-C - wage-D) )  ) / 6

  set avg-wage (  (wage-A * L-in-A) + (wage-B * L-in-B) + (wage-C * L-in-C) + (wage-D * L-in-D)  ) / 40
  set avg-wage-history lput avg-wage avg-wage-history

  if length avg-wage-history > smoothing-lookback [ set avg-wage-history but-first avg-wage-history ]
  if length avg-wage-history > 0 [ set avg-wage-last-n mean avg-wage-history ]

  set avg-cost-of-cap (  (cost-of-cap-A * F-in-A) + (cost-of-cap-B * F-in-B) + (cost-of-cap-C * F-in-C) + (cost-of-cap-D * F-in-D)  ) / 10
  set avg-cost-of-cap-history lput avg-cost-of-cap avg-cost-of-cap-history

  if length avg-cost-of-cap-history > smoothing-lookback [ set avg-cost-of-cap-history but-first avg-cost-of-cap-history ]
  if length avg-cost-of-cap-history > 0 [ set avg-cost-of-cap-last-n mean avg-cost-of-cap-history ]


  set avg-L-wealth mean ( [Wealth] of labor )
  set avg-F-Wealth mean ( [wealth] of firms )


  set partnerships-plot count partnerships * ( 200 / max-partnerships)

end





to decide-move?
  ;; If move? is 0 the turtle will wanat to stay,
  ;; if 1 will want to move to any other land,
  ;; if 2 will want to move ony to the best land
  ask labor [
    if member? patch-here low-wage-land and count my-links = 0  [ set L-move? 1 ]
    if not member? patch-here low-wage-land and not member? patch-here high-wage-land [ set L-move? 2 ]
    if member? patch-here high-wage-land or count my-links != 0 [ set L-move? 0 ]
    ]



  ask firms [
    if member? patch-here high-sum-land and not any? my-partnerships [ set F-move? 1 ]
    if not member? patch-here low-sum-land and not member? patch-here high-sum-land and not any? my-partnerships [ set F-move? 2 ]
    if member? patch-here low-sum-land [ set F-move? 0 ]
    ]



;  ask firms [
;
;    ]

end




to move-for-gain

  ask labor [
    let current-land ifelse-value member? patch-here land-A [ land-A ] [
        ifelse-value member? patch-here land-B [ land-B ] [
          ifelse-value member? patch-here land-C [ land-C ] [
            ifelse-value member? patch-here land-D [ land-D ] [ no-patches ] ] ] ]
    let other-lands patches with [
        (member? self land-A or member? self land-B or member? self land-C or member? self land-D) and not member? self current-land]


    if L-move? = 1 and random-float Labor-Chance < 3 [ move-to one-of other-lands set L-move? 0 ]      ;********* var for labor movement probability    **** for [ random 1000 < 2 ] -> level/chaotic overall capital, some wages low some high  // for [ random 100 < 2 ]  steadily rising to plateau , all wages high
    if L-move? = 2 and random-float Labor-Chance < 1 [ move-to one-of high-wage-land set L-move? 0 ]
    ]


  ask firms [
    let current-land ifelse-value member? patch-here land-A [ land-A ] [
        ifelse-value member? patch-here land-B [ land-B ] [
          ifelse-value member? patch-here land-C [ land-C ] [
            ifelse-value member? patch-here land-D [ land-D ] [ no-patches ] ] ] ]
    let other-lands patches with [
        (member? self land-A or member? self land-B or member? self land-C or member? self land-D) and not member? self current-land]


    if firms-can-relocate and f-move? = 1 and random-float firms-Chance < 3 [ move-to one-of other-lands set L-move? 0 ]      ;********* var for labor movement probability    **** for [ random 1000 < 2 ] -> level/chaotic overall capital, some wages low some high  // for [ random 100 < 2 ]  steadily rising to plateau , all wages high
    if firms-can-relocate and f-move? = 2 and random-float firms-Chance < 1 [ move-to one-of low-sum-land set L-move? 0 ]
    ]


end



to firms-link-to-laborer

  ask firms [
    let F-land no-patches
    if member? patch-here land-A [ set F-land land-A ]
    if member? patch-here land-B [ set F-land land-B ]
    if member? patch-here land-C [ set F-land land-C ]
    if member? patch-here land-D [ set F-land land-D ]


    if member? patch-here low-wage-land and firms-benefit-laborer [
      let link-count count my-links with [breed = labor-boosts ]
      while [ link-count < labor-links-per-firm ] [
        let target one-of labor with [member? patch-here F-land and not any? my-links with [ breed = labor-boosts ]  ]
        if target != nobody [ create-labor-boost-to target [set color yellow]   ]
      set link-count link-count + 1
    ]]
    ]


end


to color-turtles
  ;;  Testing / Troubleshooting Tool
  ask firms with [ any? my-partnerships ] [
    set color white
  ]

end


to form-partnerships

  ;; Determines if firms will want to form a partnership
  ask firms [
    ifelse not member? patch-here low-cost-of-cap-land and my-cap-cost - min (list cost-of-cap-A cost-of-cap-B cost-of-cap-C cost-of-cap-D) > 50  [ set seek-low-cap-cost? 1 ] [ set seek-low-cap-cost? 0 ]
    ifelse not member? patch-here low-wage-land and my-wage - min (list wage-A wage-B wage-C wage-D) > 50  [ set seek-low-wage? 1 ] [ set seek-low-wage? 0 ]
  ]


  ask one-of firms [

    if firm-partnerships and (random chance-to-partner < 1) and seek-low-wage? = 1 and count partnerships < max-partnerships [
      let poss-wage-partner firms with [ member? patch-here low-wage-land and not any? my-partnerships ]
      if any? poss-wage-partner [ create-partnership-with one-of poss-wage-partner [ set genesis-tick ticks set color orange ]   ]


    if firm-partnerships and (random chance-to-partner < 1) and seek-low-cap-cost? = 1 and count partnerships < max-partnerships  [
      let poss-cap-partner firms with [ member? patch-here low-cost-of-cap-land and not any? my-partnerships  ]
      if any? poss-cap-partner [ create-partnership-with one-of poss-cap-partner  [ set genesis-tick ticks set color white ]   ]
  ]]]



end



to manage-links

  ;; Manages the links between firms and laborers
  ask labor-boosts [
    let F-land [ patch-here ] of end1
      if member? [ patch-here ] of end1 land-A [ set F-land land-A ]
      if member? [ patch-here ] of end1 land-B [ set F-land land-B ]
      if member? [ patch-here ] of end1 land-C [ set F-land land-C ]
      if member? [ patch-here ] of end1 land-D [ set F-land land-D ]

     let L-land [ patch-here ] of end2
      if member? [ patch-here ] of end2 land-A [ set L-land land-A ]
      if member? [ patch-here ] of end2 land-B [ set L-land land-B ]
      if member? [ patch-here ] of end2 land-C [ set L-land land-C ]
      if member? [ patch-here ] of end2 land-D [ set L-land land-D ]

    if not ( F-land = L-land and member? [ patch-here ] of end1 low-wage-land and member? [ patch-here ] of end2 low-wage-land) [ die ]

  ]

  ;; Manages liks between firms.
  ask partnerships [
    let partners-wage-diff abs ( [my-wage] of end1 - [my-wage] of end2 )
    let partners-cap-diff abs ( [my-cap-cost] of end1 - [my-cap-cost] of end2 )

    if partners-wage-diff < 40 or partners-cap-diff < 40 [ die ]
  ]



  ;; Managed Partnership Expiration

  ask partnerships [
    if ticks - genesis-tick > life-of-partnerships [ die ]
  ]

end








to labor-cycle

if ( ticks mod 20 = 0 ) [
    ask one-of labor [ die ]
    crt 1 [
      let all-lands patch-set (patches with [member? self land-A or member? self land-B or member? self land-C or member? self land-D])
      move-to one-of all-lands
      while [any? other turtles-here ] [ move-to one-of low-wage-land ]  ;;**** want labor to go to low / any land ?  -->> wont deviate if goes to any land.
      set breed labor
      set color red
      set shape "person"
      set L-move? 0
      set f-move? 0
      set wealth 0
      set partnership? 0
    ]
  ]


end


@#$#@#$#@
GRAPHICS-WINDOW
380
50
817
488
-1
-1
13.0
1
10
1
1
1
0
0
0
1
-16
16
-16
16
0
0
1
ticks
30.0

BUTTON
280
80
343
113
NIL
go
T
1
T
OBSERVER
NIL
NIL
NIL
NIL
1

BUTTON
205
80
268
113
NIL
setup
NIL
1
T
OBSERVER
NIL
NIL
NIL
NIL
1

MONITOR
325
205
382
250
Firms A
F-in-A
0
1
11

MONITOR
815
205
872
250
Firms B
F-in-B
0
1
11

MONITOR
325
335
382
380
Firms C
F-in-C
0
1
11

MONITOR
815
340
872
385
Firms D
F-in-D
0
1
11

MONITOR
325
160
382
205
Labor A
L-in-A
0
1
11

MONITOR
815
160
872
205
Labor B
L-in-B
0
1
11

MONITOR
325
290
382
335
Labor C
L-in-C
0
1
11

MONITOR
815
295
872
340
Labor D
L-in-D
0
1
11

PLOT
0
490
705
775
Wages
NIL
NIL
0.0
10.0
0.0
10.0
true
true
"" ""
PENS
"A" 1.0 0 -14439633 true "" "plot wage-A"
"B" 1.0 0 -3889007 true "" "plot wage-B"
"C" 1.0 0 -6459832 true "" "plot wage-C"
"D" 1.0 0 -8732573 true "" "plot wage-D"
"Avg" 1.0 0 -2674135 true "" "plot avg-wage"
"Mid" 1.0 0 -7500403 true "" "plot 100"

SLIDER
10
90
182
123
labor-chance
labor-chance
100
10000
1800.0
100
1
NIL
HORIZONTAL

TEXTBOX
1430
695
1580
765
labor move only:\n100 - variability / chaos\n3000 - periodicity\nhigher - stabil at extremes
11
0.0
1

SLIDER
10
160
190
193
firms-chance
firms-chance
100
10000
8100.0
100
1
NIL
HORIZONTAL

PLOT
715
490
1420
775
Cost-of-capial
NIL
NIL
0.0
10.0
0.0
10.0
true
true
"" ""
PENS
"A" 1.0 0 -14439633 true "" "plot cost-of-cap-A"
"B" 1.0 0 -3889007 true "" "plot cost-of-cap-B"
"C" 1.0 0 -6459832 true "" "plot cost-of-cap-C"
"D" 1.0 0 -8732573 true "" "plot cost-of-cap-D"
"Avg" 1.0 0 -2674135 true "" "plot avg-cost-of-cap"
"Mid" 1.0 0 -7500403 true "" "plot 100"

PLOT
1430
490
1670
640
Avg Wage Gap Between Countries
NIL
NIL
0.0
10.0
0.0
10.0
true
false
"" ""
PENS
"default" 1.0 0 -16777216 true "" "plot avg-wage-gap"

SWITCH
20
125
172
158
firms-can-relocate
firms-can-relocate
0
1
-1000

SWITCH
15
220
182
253
firms-benefit-laborer
firms-benefit-laborer
0
1
-1000

SLIDER
10
255
190
288
labor-benefit
labor-benefit
1
30
20.0
0.5
1
NIL
HORIZONTAL

SLIDER
1440
300
1612
333
firm-influence
firm-influence
0.80
1
1.0
0.01
1
NIL
HORIZONTAL

TEXTBOX
1460
95
1610
151
These parameters are intended for adjusting for Calibration testing and Training the model.
11
0.0
1

TEXTBOX
1615
305
1765
331
How much the presence of firms effecrs the wage change
11
0.0
1

SLIDER
10
290
190
323
labor-links-per-firm
labor-links-per-firm
0
10
2.0
1
1
NIL
HORIZONTAL

SWITCH
15
350
185
383
firm-partnerships
firm-partnerships
0
1
-1000

SLIDER
1440
165
1612
198
wage-cost-multiplyer
wage-cost-multiplyer
1
3
1.1
0.05
1
NIL
HORIZONTAL

TEXTBOX
1615
165
1795
206
Weights low wage as being more important in firm's decision to move. [sug 1.10 ]
11
0.0
1

TEXTBOX
1445
250
1625
306
Poss coding direction: can insted have this var be dynamic and different for each firm. 
11
0.0
1

TEXTBOX
15
60
190
78
Capabilities of Agents
18
0.0
1

TEXTBOX
1440
75
1690
116
Calibration / Training Settings
18
0.0
1

SLIDER
1440
215
1612
248
capital-cost-multiplyer
capital-cost-multiplyer
1
3
1.05
0.05
1
NIL
HORIZONTAL

TEXTBOX
1580
650
1730
731
When firms are higly mobile, even a very small (wage-cost-multiplyer) above 1 will cause all wages to be suppressed.
11
0.0
1

SLIDER
10
385
190
418
chance-to-partner
chance-to-partner
100
1000
100.0
100
1
NIL
HORIZONTAL

SLIDER
10
420
190
453
life-of-partnerships
life-of-partnerships
100
5000
600.0
100
1
NIL
HORIZONTAL

SLIDER
10
455
190
488
max-partnerships
max-partnerships
1
5
3.0
1
1
NIL
HORIZONTAL

SLIDER
920
400
1097
433
smoothing-lookback
smoothing-lookback
100
10000
4000.0
100
1
NIL
HORIZONTAL

TEXTBOX
925
435
1075
461
Smooths these Averages over the lookback period.
11
0.0
1

MONITOR
1115
400
1250
445
NIL
avg-wage-last-n
0
1
11

PLOT
880
65
1410
255
Avg Wealth of FoP
NIL
NIL
0.0
10.0
0.0
10.0
true
true
"" ""
PENS
"Labor" 1.0 0 -2674135 true "" "plot avg-L-wealth"
"Firms" 1.0 0 -8630108 true "" "plot avg-F-wealth"

SLIDER
1440
345
1612
378
firms-base-wealth
firms-base-wealth
100
500
370.0
10
1
NIL
HORIZONTAL

TEXTBOX
1620
340
1810
436
When both have high mobility and there are not other factors the wealth is in balance with this set:\n400 -> when wage-cost-multiplier = 1.00\n370 -> when wage-cost-multiplier = 1.10
11
0.0
1

TEXTBOX
200
220
325
276
Links from Firms to Low Wage Labor intended to benefit the Labor's wealth.
11
0.0
1

TEXTBOX
195
355
320
425
Links between Firms in Different countries so they can access foreign factor prices.
11
0.0
1

PLOT
885
255
1365
375
Number of Partnerships
NIL
NIL
0.0
5.0
0.0
5.0
true
false
"" ""
PENS
"Partnerships" 1.0 1 -955883 true "" "plot count partnerships"

SLIDER
1440
390
1612
423
wage-change-factor
wage-change-factor
.05
2
0.65
0.05
1
NIL
HORIZONTAL

TEXTBOX
1615
215
1850
256
Weights low capital cost as being more important in firm's decision to move. [ sug: 1.00]
11
0.0
1

MONITOR
1115
450
1252
495
NIL
avg-cost-of-cap-last-n
0
1
11

TEXTBOX
5
10
635
40
 Model of International Flows of Labor and Capital.
26
0.0
1

@#$#@#$#@
# Model of International Flows of Labor and Capital. 

## WHAT IS IT?


This model looks at the ways different types of interactions between global factors of production can affect the underlying system dynamics of the markets for those factors. 

The Factors of Production in the model are agents representing **LABORERS** and **FIRMS**, with each turtle standing in for thousands to millions of individuals. Each is located within one of four regions representing different hypothetical countries. 

The Factor Markets in the countries are represented by variables associated with that territory. The variables are the local **WAGE** and the local **COST OF CAPITAL**. 

The markets (country variables) adjust based on some basic principles that are part of the _Heckscher-Ohlin Trade Theory_, that whatever factor a country has in relative abundance is less costly and factors that are relatively scarce in a country will have a higher price. [1] 


The agents can potentially move and form links that represent the following:

  - Immigration
  - Offshoring / Business Relocation
  - International Corporate Partnerships
  - Rules mandating that firms benefit the local population when moving in to take advantage of a low wage region. 

The **INPUTS** are controls that vary which of these actions are possible, to what extent and the magnitude of the effects:

- **labor-chance** / **firms-chance** The probability that a Firm or Laborer who wants to relocate is allowed to, can be adjusted for each type separately. 
- **firms-can-relocate** The ability of firms to relocate can be toggled on/off.
- **firms-benefit-laborer** Whether Firms will link to local low wage labor to benefit them can be toggles on/off.
- **labor-benefit** If they do link, the factor by which the labor's wealth is amplified is adjustable.
- **firm-partnerships** Whether Firms can link to a firm in another country can be toggled on/off. 
- **labor-links-per-firm** / **max-partnerships** The maximum number of links of each type can be specified separately. 
- **life-of-partnerships** The maximum number of ticks that a partnership link can exist for is adjustable. 


## HOW IT WORKS


### Underlying Dynamics

The dynamics at the base of the model are driven by the relative abundance or scarcity of Labor or Capital (Firms) in a country. There are 40 labor agents and 10 firm agents so the formula that modifies the wage is:
		
	    (CURRENT WAGE) + (CURRENT WAGE) X Ln[  (4x(#FIRMS)/(#LABOR)  ]
This means that if firms and labor were each divided evenly between the regions there would be 2.5 Firms and 10 Labor, causing the fraction to be 1/1 which gives a natural log of 0 so there would be no adjustment to the wage. As this fraction deviates to disproportionally favor one factor or the other, the Natural Log will become slightly positive or negative to adjust wages accordingly.
The **wage-change-factor** is multiplied by the Ln to calibrate the amount that these imbalances alter the variables. 

The Cost of Capital adjusts the same way except using the reciprocal of the fraction. 


Labor then decides, based on the local versus global wage conditions, whether it wants to relocate to another region. (Firms do the same if that setting is enabled taking into account the sum of wages and capital costs). The agents that decide they want to move are allowed to, based on random chance. This probability is set as a parameter with **labor-chance** and **firms-chance**. Each is allowed to move if a random number drawn from a sequence from 1 to "--chance" is below the small single-digit threshold. (programmed- fixed) 

To incorporate an element of randomness to represent population change, one laborer dies every set number of ticks and then a laborer is added in a randomly chosen country.


### Agent Interactions

There are two types of agent interactions that can take place along with these dynamics and they will likely affect how the dynamics unfold.

If enabled, each firm in the lowest wage regions can form a link to a specified number of laborers. The laborers that get linked to these firms will have a multiplier applied to their wealth variable. This is to model the effects of policies that would require firms to engage in actions that benefit the local population when they move in to take advantage of low costs of labor. The laborers who are linked will not be inclined to relocate but if their firm moves or the region is now longer the lowest wage region the link will end.

The other possible type of link is between firms in different regions. Firms linked in this way will calculate their wealth variable using the lower of the wage and cost of capital values associated with the regions in which they are located. This is for modeling the advantages firms may get by being in international partnerships or expanding into _trans-national corporations_.


### STEPS IN THE PROCESS

#### During SETUP:
- The regions and variables of the map or are created.
- The map is populates with the agents.
- The number of each agent in each region is recorded
- The turtles-own variables are assessed and recorded.
- The initial points of the plots are plotted.

#### During GO:
- The number of each agent in each region is recorded
- The turtles-own variables are calculated and set
- The wage formula adjusts all the wages.
- The capital cost formula adjusts the capital costs of each country.
- The relative states are assessed and assigned to variables. (e.g.: highest wage land)
- The rules for removal of any links are assessed and links are removed if necessary.
- The turtles decide if they want to try to relocate. 
- The turtles that have decided to move get a probabilistic chance of being able to move.
- Both types of links are formed if the conditions are right to add links. 
- The location of one laborer is stochastically adjusted every set number of ticks. 
- The plots are advanced.



## HOW TO USE IT   


To use this model, you can begin by setting it to have only the most basic dynamics; the labor being able to relocate, and everything else inactive. Run it this way for different settings of **labor-chance-** to see how the outputs come out differently as this changes. (Lower value for labor-chance means a higher likelihood of being able to relocate.) These outputs and patterns can be a starting point from which to gauge the changes that arise from different interactions. 

Next repeat this process with **firms-can-move** active. Adjust the probability with **firms-chance**. The outcomes from this provide more depth for the characteristics of the underlying dynamics. 

With this understanding you can begin to layer different combinations of the possible interactions and their parameters to observe how the dynamics change:

**firms-benefit-laborer** and **firm-partnerships** can be toggled on to enable these types of links. The number of each type of link is controlled by **labor-links-per-firm** and **max-partnerships**, respectively. 

The factor by which the firm to labor links will magnify the laborer's wealth is set by **labor-benefit**, the probability of a firm being able to partner by **chance-to-partner** and the maximum length of time that a partnership link will exist by **life-of-partnerships**. 

**smoothing-lookback** is a setting that can be used to come up with a more stable average for the wage and capital cost monitor outputs. It can also be used to cut off an initial transient period if the values take some time to settle into a pattern. 

The remaining settings are probably best used for calibration and training of the model. When comparing it to real-world data, adjusting these may help the model reflect real conditions more accurately. 

### Qualitative Outputs

The shapes and patterns of the plots can be assessed to give an indication of the effects of the state and conditions. For example, in the **Wages** and **Costs of Capital** **plots**, it may have long periods where different countries variables are held at their minimums and maximums punctuated by periodic changes in position then back to a more stable state, or it may have more continuous changes that never settle. If it is periodic you can try to estimate things that lengthen or shorten these stable periods. 

The **Wealth** **plot** can provide a visual reference as to how fixed or variable a state's benefits to one type of factor may be. One line may consistently be over the other or they may alternate in which is greater. They may remain fairly consistent and flat or there could be a high degree of volatility.   

The bar graph can be compared to the lines plotted above it to get a sense of what the current state of the **Number of Partnerships** does to the wealth of each.

### Quantitative Outputs

The output monitors **avg-cost-of-cap-last-n** and **avg-wage-last-n** give a smoothed average for the region variables. These could be used as single data points at the end of each of a series or model runs. 
 

## THINGS TO NOTICE


- When the WAGE-COST-MULTIPLIER is not greater than 1.00 there is the tendency for firms to all occupy one region and the model will stagnate. This setting increases the importance of low wages to the firms’ moving decisions so it seems capital costs and wages being of equal importance does not validate well. 
- When the Links are enabled for firms to benefit labor in low wage regions, this consistently has a negative effect on the global average wealth of Labor. In the model this is likely due to the fact that labor has less incentive to relocate if it has one of these links meaning there will be less immigration out of low wage countries. I do not claim to know if this setup is accurate to the real world. This effect would need to be compared to real-world data for model validation. 



## THINGS TO TRY


- In many states the labor having greater mobility than the firms helps labor, what parameters affect this in the positive and negative directions?
- In many states the firms manage to maintain a very consistent average wealth, what conditions cause this stability to break?
- With the only enabled action being mobility for both firms and labor: When both have full mobility ( --chance =100 ) labor and firms benefit from high wages and low capital costs and small wage gaps between countries. However, even a single increment of reduced labor mobility can cause both variables and Factor types to suffer worse conditions. What additional parameters could help to offset this?
- Firm partnerships are created by the firms to help themselves, in some conditions this also seems to benefit labor as well. What are the key conditions that make this mutualistic outcome arise?

## WHAT I WOULD DO DIFFERENTLY SINCE COMPLETING THE LECTURES

  - This concept would probably work better as a combination of System Dynamics Modeling along with ABM.
   
  - The code can probably be cleaned up and streamlined using Mapping and Reducing.

  - It needs a more natural way to do the probability sliders.   


## EXTENDING THE MODEL


- It could be benefited by better quantitative outputs. For example, knowing the variance of the wealth plots could provide important information. Also, the output of what percent of the ticks one link was over the other could be provided as a data point. 
- I would have liked to make a more elaborate decision process for the agents deciding if they want to move. This could be things like different agents having different decision algorithms or even having these adapt while the model runs.



## THOUGHTS ABOUT THE MODEL IN GENERAL

As I was planning this model, I did not realize how complex the basic underlying dynamics of this model get. The fact that there is such complexity in the base properties may make it difficult to derive clear data driven answers from the interaction parameter settings.




## CREDITS AND REFERENCES



[1] D. A. Lake, J. A. Frieden, and K. A. Schultz, *World Politics: Interests,   Interactions, Institutions*, 5th ed. New York: W.W. Norton & Company, 2018, pp. 311-312.
@#$#@#$#@
default
true
0
Polygon -7500403 true true 150 5 40 250 150 205 260 250

airplane
true
0
Polygon -7500403 true true 150 0 135 15 120 60 120 105 15 165 15 195 120 180 135 240 105 270 120 285 150 270 180 285 210 270 165 240 180 180 285 195 285 165 180 105 180 60 165 15

arrow
true
0
Polygon -7500403 true true 150 0 0 150 105 150 105 293 195 293 195 150 300 150

box
false
0
Polygon -7500403 true true 150 285 285 225 285 75 150 135
Polygon -7500403 true true 150 135 15 75 150 15 285 75
Polygon -7500403 true true 15 75 15 225 150 285 150 135
Line -16777216 false 150 285 150 135
Line -16777216 false 150 135 15 75
Line -16777216 false 150 135 285 75

bug
true
0
Circle -7500403 true true 96 182 108
Circle -7500403 true true 110 127 80
Circle -7500403 true true 110 75 80
Line -7500403 true 150 100 80 30
Line -7500403 true 150 100 220 30

butterfly
true
0
Polygon -7500403 true true 150 165 209 199 225 225 225 255 195 270 165 255 150 240
Polygon -7500403 true true 150 165 89 198 75 225 75 255 105 270 135 255 150 240
Polygon -7500403 true true 139 148 100 105 55 90 25 90 10 105 10 135 25 180 40 195 85 194 139 163
Polygon -7500403 true true 162 150 200 105 245 90 275 90 290 105 290 135 275 180 260 195 215 195 162 165
Polygon -16777216 true false 150 255 135 225 120 150 135 120 150 105 165 120 180 150 165 225
Circle -16777216 true false 135 90 30
Line -16777216 false 150 105 195 60
Line -16777216 false 150 105 105 60

car
false
0
Polygon -7500403 true true 300 180 279 164 261 144 240 135 226 132 213 106 203 84 185 63 159 50 135 50 75 60 0 150 0 165 0 225 300 225 300 180
Circle -16777216 true false 180 180 90
Circle -16777216 true false 30 180 90
Polygon -16777216 true false 162 80 132 78 134 135 209 135 194 105 189 96 180 89
Circle -7500403 true true 47 195 58
Circle -7500403 true true 195 195 58

circle
false
0
Circle -7500403 true true 0 0 300

circle 2
false
0
Circle -7500403 true true 0 0 300
Circle -16777216 true false 30 30 240

cow
false
0
Polygon -7500403 true true 200 193 197 249 179 249 177 196 166 187 140 189 93 191 78 179 72 211 49 209 48 181 37 149 25 120 25 89 45 72 103 84 179 75 198 76 252 64 272 81 293 103 285 121 255 121 242 118 224 167
Polygon -7500403 true true 73 210 86 251 62 249 48 208
Polygon -7500403 true true 25 114 16 195 9 204 23 213 25 200 39 123

cylinder
false
0
Circle -7500403 true true 0 0 300

dot
false
0
Circle -7500403 true true 90 90 120

face happy
false
0
Circle -7500403 true true 8 8 285
Circle -16777216 true false 60 75 60
Circle -16777216 true false 180 75 60
Polygon -16777216 true false 150 255 90 239 62 213 47 191 67 179 90 203 109 218 150 225 192 218 210 203 227 181 251 194 236 217 212 240

face neutral
false
0
Circle -7500403 true true 8 7 285
Circle -16777216 true false 60 75 60
Circle -16777216 true false 180 75 60
Rectangle -16777216 true false 60 195 240 225

face sad
false
0
Circle -7500403 true true 8 8 285
Circle -16777216 true false 60 75 60
Circle -16777216 true false 180 75 60
Polygon -16777216 true false 150 168 90 184 62 210 47 232 67 244 90 220 109 205 150 198 192 205 210 220 227 242 251 229 236 206 212 183

factory
false
0
Rectangle -7500403 true true 76 194 285 270
Rectangle -7500403 true true 36 95 59 231
Rectangle -16777216 true false 90 210 270 240
Line -7500403 true 90 195 90 255
Line -7500403 true 120 195 120 255
Line -7500403 true 150 195 150 240
Line -7500403 true 180 195 180 255
Line -7500403 true 210 210 210 240
Line -7500403 true 240 210 240 240
Line -7500403 true 90 225 270 225
Circle -1 true false 37 73 32
Circle -1 true false 55 38 54
Circle -1 true false 96 21 42
Circle -1 true false 105 40 32
Circle -1 true false 129 19 42
Rectangle -7500403 true true 14 228 78 270

fish
false
0
Polygon -1 true false 44 131 21 87 15 86 0 120 15 150 0 180 13 214 20 212 45 166
Polygon -1 true false 135 195 119 235 95 218 76 210 46 204 60 165
Polygon -1 true false 75 45 83 77 71 103 86 114 166 78 135 60
Polygon -7500403 true true 30 136 151 77 226 81 280 119 292 146 292 160 287 170 270 195 195 210 151 212 30 166
Circle -16777216 true false 215 106 30

flag
false
0
Rectangle -7500403 true true 60 15 75 300
Polygon -7500403 true true 90 150 270 90 90 30
Line -7500403 true 75 135 90 135
Line -7500403 true 75 45 90 45

flower
false
0
Polygon -10899396 true false 135 120 165 165 180 210 180 240 150 300 165 300 195 240 195 195 165 135
Circle -7500403 true true 85 132 38
Circle -7500403 true true 130 147 38
Circle -7500403 true true 192 85 38
Circle -7500403 true true 85 40 38
Circle -7500403 true true 177 40 38
Circle -7500403 true true 177 132 38
Circle -7500403 true true 70 85 38
Circle -7500403 true true 130 25 38
Circle -7500403 true true 96 51 108
Circle -16777216 true false 113 68 74
Polygon -10899396 true false 189 233 219 188 249 173 279 188 234 218
Polygon -10899396 true false 180 255 150 210 105 210 75 240 135 240

house
false
0
Rectangle -7500403 true true 45 120 255 285
Rectangle -16777216 true false 120 210 180 285
Polygon -7500403 true true 15 120 150 15 285 120
Line -16777216 false 30 120 270 120

leaf
false
0
Polygon -7500403 true true 150 210 135 195 120 210 60 210 30 195 60 180 60 165 15 135 30 120 15 105 40 104 45 90 60 90 90 105 105 120 120 120 105 60 120 60 135 30 150 15 165 30 180 60 195 60 180 120 195 120 210 105 240 90 255 90 263 104 285 105 270 120 285 135 240 165 240 180 270 195 240 210 180 210 165 195
Polygon -7500403 true true 135 195 135 240 120 255 105 255 105 285 135 285 165 240 165 195

line
true
0
Line -7500403 true 150 0 150 300

line half
true
0
Line -7500403 true 150 0 150 150

pentagon
false
0
Polygon -7500403 true true 150 15 15 120 60 285 240 285 285 120

person
false
0
Circle -7500403 true true 110 5 80
Polygon -7500403 true true 105 90 120 195 90 285 105 300 135 300 150 225 165 300 195 300 210 285 180 195 195 90
Rectangle -7500403 true true 127 79 172 94
Polygon -7500403 true true 195 90 240 150 225 180 165 105
Polygon -7500403 true true 105 90 60 150 75 180 135 105

plant
false
0
Rectangle -7500403 true true 135 90 165 300
Polygon -7500403 true true 135 255 90 210 45 195 75 255 135 285
Polygon -7500403 true true 165 255 210 210 255 195 225 255 165 285
Polygon -7500403 true true 135 180 90 135 45 120 75 180 135 210
Polygon -7500403 true true 165 180 165 210 225 180 255 120 210 135
Polygon -7500403 true true 135 105 90 60 45 45 75 105 135 135
Polygon -7500403 true true 165 105 165 135 225 105 255 45 210 60
Polygon -7500403 true true 135 90 120 45 150 15 180 45 165 90

sheep
false
15
Circle -1 true true 203 65 88
Circle -1 true true 70 65 162
Circle -1 true true 150 105 120
Polygon -7500403 true false 218 120 240 165 255 165 278 120
Circle -7500403 true false 214 72 67
Rectangle -1 true true 164 223 179 298
Polygon -1 true true 45 285 30 285 30 240 15 195 45 210
Circle -1 true true 3 83 150
Rectangle -1 true true 65 221 80 296
Polygon -1 true true 195 285 210 285 210 240 240 210 195 210
Polygon -7500403 true false 276 85 285 105 302 99 294 83
Polygon -7500403 true false 219 85 210 105 193 99 201 83

square
false
0
Rectangle -7500403 true true 30 30 270 270

square 2
false
0
Rectangle -7500403 true true 30 30 270 270
Rectangle -16777216 true false 60 60 240 240

star
false
0
Polygon -7500403 true true 151 1 185 108 298 108 207 175 242 282 151 216 59 282 94 175 3 108 116 108

target
false
0
Circle -7500403 true true 0 0 300
Circle -16777216 true false 30 30 240
Circle -7500403 true true 60 60 180
Circle -16777216 true false 90 90 120
Circle -7500403 true true 120 120 60

tree
false
0
Circle -7500403 true true 118 3 94
Rectangle -6459832 true false 120 195 180 300
Circle -7500403 true true 65 21 108
Circle -7500403 true true 116 41 127
Circle -7500403 true true 45 90 120
Circle -7500403 true true 104 74 152

triangle
false
0
Polygon -7500403 true true 150 30 15 255 285 255

triangle 2
false
0
Polygon -7500403 true true 150 30 15 255 285 255
Polygon -16777216 true false 151 99 225 223 75 224

truck
false
0
Rectangle -7500403 true true 4 45 195 187
Polygon -7500403 true true 296 193 296 150 259 134 244 104 208 104 207 194
Rectangle -1 true false 195 60 195 105
Polygon -16777216 true false 238 112 252 141 219 141 218 112
Circle -16777216 true false 234 174 42
Rectangle -7500403 true true 181 185 214 194
Circle -16777216 true false 144 174 42
Circle -16777216 true false 24 174 42
Circle -7500403 false true 24 174 42
Circle -7500403 false true 144 174 42
Circle -7500403 false true 234 174 42

turtle
true
0
Polygon -10899396 true false 215 204 240 233 246 254 228 266 215 252 193 210
Polygon -10899396 true false 195 90 225 75 245 75 260 89 269 108 261 124 240 105 225 105 210 105
Polygon -10899396 true false 105 90 75 75 55 75 40 89 31 108 39 124 60 105 75 105 90 105
Polygon -10899396 true false 132 85 134 64 107 51 108 17 150 2 192 18 192 52 169 65 172 87
Polygon -10899396 true false 85 204 60 233 54 254 72 266 85 252 107 210
Polygon -7500403 true true 119 75 179 75 209 101 224 135 220 225 175 261 128 261 81 224 74 135 88 99

wheel
false
0
Circle -7500403 true true 3 3 294
Circle -16777216 true false 30 30 240
Line -7500403 true 150 285 150 15
Line -7500403 true 15 150 285 150
Circle -7500403 true true 120 120 60
Line -7500403 true 216 40 79 269
Line -7500403 true 40 84 269 221
Line -7500403 true 40 216 269 79
Line -7500403 true 84 40 221 269

wolf
false
0
Polygon -16777216 true false 253 133 245 131 245 133
Polygon -7500403 true true 2 194 13 197 30 191 38 193 38 205 20 226 20 257 27 265 38 266 40 260 31 253 31 230 60 206 68 198 75 209 66 228 65 243 82 261 84 268 100 267 103 261 77 239 79 231 100 207 98 196 119 201 143 202 160 195 166 210 172 213 173 238 167 251 160 248 154 265 169 264 178 247 186 240 198 260 200 271 217 271 219 262 207 258 195 230 192 198 210 184 227 164 242 144 259 145 284 151 277 141 293 140 299 134 297 127 273 119 270 105
Polygon -7500403 true true -1 195 14 180 36 166 40 153 53 140 82 131 134 133 159 126 188 115 227 108 236 102 238 98 268 86 269 92 281 87 269 103 269 113

x
false
0
Polygon -7500403 true true 270 75 225 30 30 225 75 270
Polygon -7500403 true true 30 75 75 30 270 225 225 270
@#$#@#$#@
NetLogo 6.3.0
@#$#@#$#@
@#$#@#$#@
@#$#@#$#@
@#$#@#$#@
@#$#@#$#@
default
0.0
-0.2 0 0.0 1.0
0.0 1 1.0 0.0
0.2 0 0.0 1.0
link direction
true
0
Line -7500403 true 150 150 90 180
Line -7500403 true 150 150 210 180
@#$#@#$#@
1
@#$#@#$#@
