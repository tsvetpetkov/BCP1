#####
import random
#####


#####
### Monte Carlo Play
# Offers: Always Extend Random Offers.
# Acceptance: Always Accept at Random.
def monte_carlo(prd: int, stat_pts: int, num_acc: int, prop_earn: int, resp_earn: int) -> (int, int, int, int):
    accept = random.randint(0, 1)
    
    if accept == 1:
        num_acc += 1
        
        if stat_pts < 100:
            stat_pts += 25
        
        offer = random.randint(0, 100)
        
        prop_earn += 100 - offer
        resp_earn += offer
    else:
        stat_pts -= random.randint(0, 1) * 50
        
        if stat_pts > 0:
            resp_earn += 100
    
    return (stat_pts, num_acc, prop_earn, resp_earn)
#####


#####
### Backward Induction Under Nondisclosure
# Offers: Always Extend 0¢ Offers.
# Acceptance: Always Accept Except When:
# 1) Status Points are Greater Than 50; 2) in Period 9 with Less Than 50 Status Points; 3) in Period 10.
def bwd_induct_soln_nondisc(prd: int, stat_pts: int, num_acc: int, prop_earn: int, resp_earn: int) -> (int, int, int, int):
    if (stat_pts > 50) | (prd == 9 & stat_pts < 50) | (prd == 10):
        stat_pts -= random.randint(0, 1) * 50
        
        if stat_pts > 0:
            resp_earn += 100
    else:
        num_acc += 1
        
        if stat_pts < 100:
            stat_pts += 25
        
        prop_earn += 100
    
    return (stat_pts, num_acc, prop_earn, resp_earn)
#####


#####
### Simulate Game Type Conditional on Positive Status Points
# Type 1: Monte Carlo Play (sim_type = 'mcs')
# Type 2: Backward Induction Under Nondisclosure (sim_type = 'bis_n')
def simulate_game(sim_type: str, num_sim: int = 10000000, num_prd: int = 10) -> (dict, dict, dict, dict):
    num_active_sim = {}
    num_accept_sim = {}
    
    prop_earn_sim = {}
    resp_earn_sim = {}
    
    for i in range(1, num_sim + 1):
        num_active_prd = {}
        num_accept_prd = {}
        
        prop_earn_prd = {}
        resp_earn_prd = {}
        
        status_pts = 100
        
        num_active = 0
        num_accept = 0
        
        prop_earnings = 0
        resp_earnings = 0
        
        for j in range(1, num_prd + 1):
            if status_pts > 0:
                num_active += 1
                
                if sim_type == 'mcs':
                    status_pts, num_accept, prop_earnings, resp_earnings = monte_carlo(j, status_pts, num_accept, prop_earnings, resp_earnings)
                elif sim_type == 'bis_n':
                    status_pts, num_accept, prop_earnings, resp_earnings = bwd_induct_soln_nondisc(j, status_pts, num_accept, prop_earnings, resp_earnings)
                else:
                    raise Exception('Possible simulation types are: ' + str(['mcs', 'bis_n']))
            
            num_active_prd[j] = num_active
            num_accept_prd[j] = num_accept
            
            prop_earn_prd[j] = prop_earnings
            resp_earn_prd[j] = resp_earnings
        
        num_active_sim[i] = num_active_prd
        num_accept_sim[i] = num_accept_prd
        
        prop_earn_sim[i] = prop_earn_prd
        resp_earn_sim[i] = resp_earn_prd
    
    num_active_avg = {}
    num_accept_avg = {}
    
    prop_earn_avg = {}
    resp_earn_avg = {}
    
    for j in range(1, num_prd + 1):
        num_active_avg[j] = 0
        num_accept_avg[j] = 0
        
        prop_earn_avg[j] = 0
        resp_earn_avg[j] = 0
        
        for i in range(1, num_sim + 1):
            num_active_avg[j] += num_active_sim[i][j]
            num_accept_avg[j] += num_accept_sim[i][j]
            
            prop_earn_avg[j] += prop_earn_sim[i][j]
            resp_earn_avg[j] += resp_earn_sim[i][j]
        
        num_active_avg[j] = num_active_avg[j] / num_sim
        num_accept_avg[j] = num_accept_avg[j] / num_sim
        
        prop_earn_avg[j] = prop_earn_avg[j] / num_sim
        resp_earn_avg[j] = resp_earn_avg[j] / num_sim
    
    return (num_active_avg, num_accept_avg, prop_earn_avg, resp_earn_avg)
#####