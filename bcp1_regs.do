//
//// BCP1 Stata Command File
//

clear all


//// SETUP DATA

// Load Data
import delimited using "data/bcp1_choice_data.csv", clear
save "data/bcp1_choice_data.dta", replace

import delimited using "data/bcp1_player_data.csv", clear
save "data/bcp1_player_data.dta", replace

// Merge Data
use "data/bcp1_choice_data.dta"
merge m:1 player_id using "data/bcp1_player_data.dta"

// Create Panel
encode player_id, gen(player_id_num)
xtset player_id_num period


//// GENERATE FEATURES

// Treatment Flags
gen non_disc = (treatment == "non_disc")
gen man_disc = (treatment == "man_disc")
gen opt_disc = (treatment == "opt_disc")

// Round Flags
gen round_23 = (round > 1)
gen round_3 = (round == 3)

// Risk Tolerance Level
egen risk_tol_lvl = rowtotal(risk_tol_choice_**_opt_a_flag)

// Known Status Points Flag
gen status_pts_known_flag = l.accept
replace status_pts_known_flag = 1 if (period == 1 | period == 11 | period == 21)

// Period Starting Status Points
gen status_pts_period_start = l.status_pts_period_end
replace status_pts_period_start = 100 if (period == 1 | period == 11 | period == 21)

// Low Status Points Flag
gen low_sp = status_pts_period_start <= 50

// Offer × Low Status Points Interaction Term
gen offer_low_sp = offer * low_sp

// Opt-Disc × Disclose Flag
gen od_disclose = opt_disc * disclose

// Disclose Interaction Flags
gen offer_disclose = offer * disclose
gen low_sp_disclose = low_sp * disclose
gen offer_low_sp_disclose = offer_low_sp * disclose
gen round_23_disclose = round_23 * disclose
gen round_3_disclose = round_3 * disclose

// Opt-Disc Interaction Flags
gen offer_od = offer * opt_disc
gen low_sp_od = low_sp * opt_disc
gen offer_low_sp_od = offer_low_sp * opt_disc
gen round_23_od = round_23 * opt_disc
gen round_3_od = round_3 * opt_disc

// Opt-Disc × Disclose Interaction Flags
gen offer_od_disclose = offer * od_disclose
gen low_sp_od_disclose = low_sp * od_disclose
gen offer_low_sp_od_disclose = offer_low_sp * od_disclose
gen round_23_od_disclose = round_23 * od_disclose
gen round_3_od_disclose = round_3 * od_disclose


//// BEGIN LOGGING
log using "tables/bcp1_log.smcl", replace


//// SUMMARY STATS

// ND, Round 1
sum offer disclose earn_period if player_type == 1 & non_disc == 1 & round == 1
sum accept status_pts_period_end earn_period if player_type == 2 & non_disc == 1 & round == 1

// ND, Round 2
sum offer disclose earn_period if player_type == 1 & non_disc == 1 & round == 2
sum accept status_pts_period_end earn_period if player_type == 2 & non_disc == 1 & round == 2

// ND, Round 3
sum offer disclose earn_period if player_type == 1 & non_disc == 1 & round == 3
sum accept status_pts_period_end earn_period if player_type == 2 & non_disc == 1 & round == 3

// MD, Round 1
sum offer disclose earn_period if player_type == 1 & man_disc == 1 & round == 1
sum accept status_pts_period_end earn_period if player_type == 2 & man_disc == 1 & round == 1

// MD, Round 2
sum offer disclose earn_period if player_type == 1 & man_disc == 1 & round == 2
sum accept status_pts_period_end earn_period if player_type == 2 & man_disc == 1 & round == 2

// MD, Round 3
sum offer disclose earn_period if player_type == 1 & man_disc == 1 & round == 3
sum accept status_pts_period_end earn_period if player_type == 2 & man_disc == 1 & round == 3

// OD, Round 1
sum offer disclose earn_period if player_type == 1 & opt_disc == 1 & round == 1
sum accept status_pts_period_end earn_period if player_type == 2 & opt_disc == 1 & round == 1

// OD, Round 2
sum offer disclose earn_period if player_type == 1 & opt_disc == 1 & round == 2
sum accept status_pts_period_end earn_period if player_type == 2 & opt_disc == 1 & round == 2

// OD, Round 3
sum offer disclose earn_period if player_type == 1 & opt_disc == 1 & round == 3
sum accept status_pts_period_end earn_period if player_type == 2 & opt_disc == 1 & round == 3

// OD, Hidden, Round 1
sum offer accept if player_type == 2 & opt_disc == 1 & disclose == 0 & round == 1

// OD, Hidden, Round 2
sum offer accept if player_type == 2 & opt_disc == 1 & disclose == 0 & round == 2

// OD, Hidden, Round 3
sum offer accept if player_type == 2 & opt_disc == 1 & disclose == 0 & round == 3

// OD, Disclosed, Round 1
sum offer accept if player_type == 2 & opt_disc == 1 & disclose == 1 & round == 1

// OD, Disclosed, Round 2
sum offer accept if player_type == 2 & opt_disc == 1 & disclose == 1 & round == 2

// OD, Disclosed, Round 3
sum offer accept if player_type == 2 & opt_disc == 1 & disclose == 1 & round == 3


//// OFFERS, REGRESSIONS
est clear

// Round 1
eststo: xtreg offer ///
			  disclose opt_disc od_disclose ///
			  status_pts_known_flag risk_tol_lvl ///
		if player_type == 1 & round == 1, re vce(cluster pair_id)

// Round 2
eststo: xtreg offer ///
			  disclose opt_disc od_disclose ///
			  status_pts_known_flag risk_tol_lvl ///
		if player_type == 1 & round == 2, re vce(cluster pair_id)

// Round 3
eststo: xtreg offer ///
			  disclose opt_disc od_disclose ///
			  status_pts_known_flag risk_tol_lvl ///
		if player_type == 1 & round == 3, re vce(cluster pair_id)

// All Rounds
eststo: xtreg offer ///
			  disclose opt_disc od_disclose ///
			  status_pts_known_flag risk_tol_lvl ///
			  round_23 round_23_disclose round_23_od round_23_od_disclose ///
			  round_3 round_3_disclose round_3_od round_3_od_disclose ///
		if player_type == 1, re vce(cluster pair_id)

// Latex Table
esttab using "tables/offer_ols_regs.tex", ///
se(2) b(2) label replace ///
title(Results from Random-Effects OLS Regressions of Offer) ///
mtitles("Round 1" "Round 2" "Round 3" "All Rounds") ///
keep(_cons disclose opt_disc od_disclose ///
	 status_pts_known_flag risk_tol_lvl ///
	 round_23 round_23_disclose round_23_od round_23_od_disclose ///
	 round_3 round_3_disclose round_3_od round_3_od_disclose) ///
coeflabels(_cons "Intercept" disclose "Disclose" opt_disc "OD" od_disclose "OD × Disclose" ///
		   status_pts_known_flag "Status Points Known" risk_tol_lvl "Risk Tolerance Level" ///
		   round_23 "Round 2\&3" round_23_disclose "Round 2\&3 × Disclose" round_23_od "Round 2\&3 × OD" round_23_od_disclose "Round 2\&3 × OD × Disclose" ///
		   round_3 "Round 3" round_3_disclose "Round 3 × Disclose" round_3_od "Round 3 × OD" round_3_od_disclose "Round 3 × OD × Disclose") ///
scalars(r2_o rho)


//// OFFERS, LEVENE'S TEST

// ND vs MD, Round 1
robvar offer if player_type == 1 & opt_disc == 0 & round == 1, by(man_disc)

// ND vs MD, Round 2
robvar offer if player_type == 1 & opt_disc == 0 & round == 2, by(man_disc)

// ND vs MD, Round 3
robvar offer if player_type == 1 & opt_disc == 0 & round == 3, by(man_disc)

// ND vs MD, All Rounds
robvar offer if player_type == 1 & opt_disc == 0, by(man_disc)

// OD, Hidden vs Disclosed, Round 1
robvar offer if player_type == 1 & opt_disc == 1 & round == 1, by(disclose)

// OD, Hidden vs Disclosed, Round 2
robvar offer if player_type == 1 & opt_disc == 1 & round == 2, by(disclose)

// OD, Hidden vs Disclosed, Round 3
robvar offer if player_type == 1 & opt_disc == 1 & round == 3, by(disclose)

// OD, Hidden vs Disclosed, All Rounds
robvar offer if player_type == 1 & opt_disc == 1, by(disclose)


// ACCEPTANCE, REGRESSIONS (OLS)
est clear

// Round 1
eststo: xtreg accept ///
			  disclose opt_disc od_disclose ///
			  offer offer_disclose offer_od offer_od_disclose ///
			  low_sp low_sp_disclose low_sp_od low_sp_od_disclose ///
			  offer_low_sp offer_low_sp_disclose offer_low_sp_od offer_low_sp_od_disclose ///
			  risk_tol_lvl ///
		if player_type == 2 & round == 1, re vce(cluster pair_id)

predict accept_hat_r1 if player_type == 2 & round == 1, xb
count if accept_hat_r1 >= 0 & accept_hat_r1 <= 1
display "(Round 1) Share of fitted values in [0, 1]: " round(r(N) / e(N), 0.0001)

// Round 2
eststo: xtreg accept ///
			  disclose opt_disc od_disclose ///
			  offer offer_disclose offer_od offer_od_disclose ///
			  low_sp low_sp_disclose low_sp_od low_sp_od_disclose ///
			  offer_low_sp offer_low_sp_disclose offer_low_sp_od offer_low_sp_od_disclose ///
			  risk_tol_lvl ///
		if player_type == 2 & round == 2, re vce(cluster pair_id)

predict accept_hat_r2 if player_type == 2 & round == 2, xb
count if accept_hat_r2 >= 0 & accept_hat_r2 <= 1
display "(Round 2) Share of fitted values in [0, 1]: " round(r(N) / e(N), 0.0001)

// Round 3
eststo: xtreg accept ///
			  disclose opt_disc od_disclose ///
			  offer offer_disclose offer_od offer_od_disclose ///
			  low_sp low_sp_disclose low_sp_od low_sp_od_disclose ///
			  offer_low_sp offer_low_sp_disclose offer_low_sp_od offer_low_sp_od_disclose ///
			  risk_tol_lvl ///
		if player_type == 2 & round == 3, re vce(cluster pair_id)

predict accept_hat_r3 if player_type == 2 & round == 3, xb
count if accept_hat_r3 >= 0 & accept_hat_r3 <= 1
display "(Round 3) Share of fitted values in [0, 1]: " round(r(N) / e(N), 0.0001)

// All Rounds
eststo: xtreg accept ///
			  disclose opt_disc od_disclose ///
			  offer offer_disclose offer_od offer_od_disclose ///
			  low_sp low_sp_disclose low_sp_od low_sp_od_disclose ///
			  offer_low_sp offer_low_sp_disclose offer_low_sp_od offer_low_sp_od_disclose ///
			  risk_tol_lvl ///
			  round_23 round_23_disclose round_23_od round_23_od_disclose ///
			  round_3 round_3_disclose round_3_od round_3_od_disclose ///
		if player_type == 2, re vce(cluster pair_id)

predict accept_hat_all if player_type == 2, xb
count if accept_hat_all >= 0 & accept_hat_all <= 1
display "(All Rounds) Share of fitted values in [0, 1]: " round(r(N) / e(N), 0.0001)

// Latex Table
esttab using "tables/accept_ols_regs.tex", ///
se(4) b(4) label replace ///
title(Results from Random-Effects OLS Regressions of Accept) ///
mtitles("Round 1" "Round 2" "Round 3" "All Rounds") ///
keep(_cons disclose opt_disc od_disclose ///
	 offer offer_disclose offer_od offer_od_disclose ///
	 low_sp low_sp_disclose low_sp_od low_sp_od_disclose ///
	 offer_low_sp offer_low_sp_disclose offer_low_sp_od offer_low_sp_od_disclose ///
	 risk_tol_lvl ///
	 round_23 round_23_disclose round_23_od round_23_od_disclose ///
	 round_3 round_3_disclose round_3_od round_3_od_disclose) ///
coeflabels(_cons "Intercept" disclose "Disclose" opt_disc "OD" od_disclose "OD × Disclose" ///
		   offer "Offer" offer_disclose "Offer × Disclose" offer_od "Offer × OD" offer_od_disclose "Offer × OD × Disclose" ///
		   low_sp "Low SP" low_sp_disclose "Low SP × Disclose" low_sp_od "Low SP × OD" low_sp_od_disclose "Low SP × OD × Disclose" ///
		   offer_low_sp "Offer × Low SP" offer_low_sp_disclose "Offer × Low SP × Disclose" offer_low_sp_od "Offer × Low SP × OD" offer_low_sp_od_disclose "Offer × Low SP × OD × Disclose" ///
		   risk_tol_lvl "Risk Tolerance Level" ///
		   round_23 "Round 2\&3" round_23_disclose "Round 2\&3 × Disclose" round_23_od "Round 2\&3 × OD" round_23_od_disclose "Round 2\&3 × OD × Disclose" ///
		   round_3 "Round 3" round_3_disclose "Round 3 × Disclose" round_3_od "Round 3 × OD" round_3_od_disclose "Round 3 × OD × Disclose") ///
scalars(r2_o rho)


// ACCEPTANCE, REGRESSIONS (PROBIT)
est clear

// Round 1
quietly xtprobit accept ///
				 disclose opt_disc od_disclose ///
				 offer offer_disclose offer_od offer_od_disclose ///
				 low_sp low_sp_disclose low_sp_od low_sp_od_disclose ///
				 offer_low_sp offer_low_sp_disclose offer_low_sp_od offer_low_sp_od_disclose ///
				 risk_tol_lvl ///
		if player_type == 2 & round == 1, re vce(cluster pair_id)

eststo: margins, dydx(disclose opt_disc od_disclose ///
					  offer offer_disclose offer_od offer_od_disclos ///
					  low_sp low_sp_disclose low_sp_od low_sp_od_disclose ///
					  offer_low_sp offer_low_sp_disclose offer_low_sp_od offer_low_sp_od_disclose ///
					  risk_tol_lvl) ///
				 atmeans post

// Round 2
quietly xtprobit accept ///
				 disclose opt_disc od_disclose ///
				 offer offer_disclose offer_od offer_od_disclose ///
				 low_sp low_sp_disclose low_sp_od low_sp_od_disclose ///
				 offer_low_sp offer_low_sp_disclose offer_low_sp_od offer_low_sp_od_disclose ///
				 risk_tol_lvl ///
		if player_type == 2 & round == 2, re vce(cluster pair_id)

eststo: margins, dydx(disclose opt_disc od_disclose ///
					  offer offer_disclose offer_od offer_od_disclos ///
					  low_sp low_sp_disclose low_sp_od low_sp_od_disclose ///
					  offer_low_sp offer_low_sp_disclose offer_low_sp_od offer_low_sp_od_disclose ///
					  risk_tol_lvl) ///
				 atmeans post

// Round 3
quietly xtprobit accept ///
				 disclose opt_disc od_disclose ///
				 offer offer_disclose offer_od offer_od_disclose ///
				 low_sp low_sp_disclose low_sp_od low_sp_od_disclose ///
				 offer_low_sp offer_low_sp_disclose offer_low_sp_od offer_low_sp_od_disclose ///
				 risk_tol_lvl ///
		if player_type == 2 & round == 3, re vce(cluster pair_id)

eststo: margins, dydx(disclose opt_disc od_disclose ///
					  offer offer_disclose offer_od offer_od_disclos ///
					  low_sp low_sp_disclose low_sp_od low_sp_od_disclose ///
					  offer_low_sp offer_low_sp_disclose offer_low_sp_od offer_low_sp_od_disclose ///
					  risk_tol_lvl) ///
				 atmeans post

// All Rounds
quietly xtprobit accept ///
				 disclose opt_disc od_disclose ///
				 offer offer_disclose offer_od offer_od_disclose ///
				 low_sp low_sp_disclose low_sp_od low_sp_od_disclose ///
				 offer_low_sp offer_low_sp_disclose offer_low_sp_od offer_low_sp_od_disclose ///
				 risk_tol_lvl ///
				 round_23 round_23_disclose round_23_od round_23_od_disclose ///
				 round_3 round_3_disclose round_3_od round_3_od_disclose ///
		if player_type == 2, re vce(cluster pair_id)

eststo: margins, dydx(disclose opt_disc od_disclose ///
					  offer offer_disclose offer_od offer_od_disclos ///
					  low_sp low_sp_disclose low_sp_od low_sp_od_disclose ///
					  offer_low_sp offer_low_sp_disclose offer_low_sp_od offer_low_sp_od_disclose ///
					  risk_tol_lvl ///
					  round_23 round_23_disclose round_23_od round_23_od_disclose ///
					  round_3 round_3_disclose round_3_od round_3_od_disclose) ///
				 atmeans post

// Latex Table
esttab using "tables/accept_probit_regs.tex", ///
se(4) b(4) label replace ///
title(Results from Random-Effects Probit Regressions of Accept) ///
mtitles("Round 1" "Round 2" "Round 3" "All Rounds") ///
keep(disclose opt_disc od_disclose ///
	 offer offer_disclose offer_od offer_od_disclose ///
	 low_sp low_sp_disclose low_sp_od low_sp_od_disclose ///
	 offer_low_sp offer_low_sp_disclose offer_low_sp_od offer_low_sp_od_disclose ///
	 risk_tol_lvl ///
	 round_23 round_23_disclose round_23_od round_23_od_disclose ///
	 round_3 round_3_disclose round_3_od round_3_od_disclose) ///
coeflabels(disclose "Disclose" opt_disc "OD" od_disclose "OD × Disclose" ///
		   offer "Offer" offer_disclose "Offer × Disclose" offer_od "Offer × OD" offer_od_disclose "Offer × OD × Disclose" ///
		   low_sp "Low SP" low_sp_disclose "Low SP × Disclose" low_sp_od "Low SP × OD" low_sp_od_disclose "Low SP × OD × Disclose" ///
		   offer_low_sp "Offer × Low SP" offer_low_sp_disclose "Offer × Low SP × Disclose" offer_low_sp_od "Offer × Low SP × OD" offer_low_sp_od_disclose "Offer × Low SP × OD × Disclose" ///
		   risk_tol_lvl "Risk Tolerance Level" ///
		   round_23 "Round 2\&3" round_23_disclose "Round 2\&3 × Disclose" round_23_od "Round 2\&3 × OD" round_23_od_disclose "Round 2\&3 × OD × Disclose" ///
		   round_3 "Round 3" round_3_disclose "Round 3 × Disclose" round_3_od "Round 3 × OD" round_3_od_disclose "Round 3 × OD × Disclose")


//// RISK TOLERANCE

// ND, Proposer
tab risk_tol_lvl if non_disc == 1 & period == 1 & player_type == 1
sum risk_tol_lvl if non_disc == 1 & period == 1 & player_type == 1

// ND, Responder
tab risk_tol_lvl if non_disc == 1 & period == 1 & player_type == 2
sum risk_tol_lvl if non_disc == 1 & period == 1 & player_type == 2

// MD, Proposer
tab risk_tol_lvl if man_disc == 1 & period == 1 & player_type == 1
sum risk_tol_lvl if man_disc == 1 & period == 1 & player_type == 1

// MD, Responder
tab risk_tol_lvl if man_disc == 1 & period == 1 & player_type == 2
sum risk_tol_lvl if man_disc == 1 & period == 1 & player_type == 2

// OD, Proposer
tab risk_tol_lvl if opt_disc == 1 & period == 1 & player_type == 1
sum risk_tol_lvl if opt_disc == 1 & period == 1 & player_type == 1

// OD, Responder
tab risk_tol_lvl if opt_disc == 1 & period == 1 & player_type == 2
sum risk_tol_lvl if opt_disc == 1 & period == 1 & player_type == 2


//// OFFERS
sum offer if player_type == 1 & non_disc == 1
sum offer if player_type == 1 & man_disc == 1
sum offer if player_type == 1 & opt_disc == 1

tab offer if player_type == 1 & non_disc == 1 & round == 1
tab offer if player_type == 1 & non_disc == 1 & round == 2
tab offer if player_type == 1 & non_disc == 1 & round == 3

tab offer if player_type == 1 & opt_disc == 1 & disclose == 0 & round == 1
tab offer if player_type == 1 & opt_disc == 1 & disclose == 0 & round == 2
tab offer if player_type == 1 & opt_disc == 1 & disclose == 0 & round == 3


//// ACCEPTANCE RATES
tab accept if player_type == 2 & non_disc == 1
tab accept if player_type == 2 & man_disc == 1

tab accept if player_type == 2 & opt_disc == 1 & disclose == 0
tab accept if player_type == 2 & opt_disc == 1 & disclose == 1


//// STOP LOGGING
log close