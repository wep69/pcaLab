"""Independent reference experiments; no pcaLab or R execution.
Usage: python build_reference.py <pcaLab source root> <output directory>.
"""
import sys, json, csv
from pathlib import Path
import numpy as np, pandas as pd
from scipy.optimize import linear_sum_assignment
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
P=Path(sys.argv[1]); O=Path(sys.argv[2]); F=O/'figuresR07'; F.mkdir(parents=True,exist_ok=True)
D=P/'inst/validation/editorial09BR01/datasets'
plt.rcParams.update({'font.size':10,'axes.spines.top':False,'axes.spines.right':False,'svg.fonttype':'none','figure.figsize':(7,4)})
rng=np.random.default_rng(90723); metrics=[]; inventory=[]; checks={}
def metric(case,key,val): metrics.append(dict(case=case,metric=key,value=float(val)))
def check(key,value): checks[key]=bool(value); assert value,key
def save(i,j,title,caption):
 name=f'v{i}_{j:02d}.svg'; plt.gcf().suptitle(title,fontsize=13); plt.tight_layout(); plt.savefig(F/name,bbox_inches='tight');plt.close();inventory.append(dict(file=name,vignette=i,title=title,caption=caption))
def pca(X,scale=True):
 X=np.asarray(X,dtype=float); Z=X-X.mean(0); sd=Z.std(0,ddof=1); Z=Z/sd if scale else Z
 e,v=np.linalg.eigh(Z.T@Z/(len(Z)-1));e=e[::-1];v=v[:,::-1];return e,v,Z
# 23: exact block resampling support and longitudinal unit resampling.
g2=pd.read_csv(D/'G02.csv');g3=pd.read_csv(D/'G03.csv');g6=pd.read_csv(D/'G06.csv');g7=pd.read_csv(D/'G07.csv');g11=pd.read_csv(D/'G11.csv')
B=999; ids=g2.block.unique(); cols=['V1','V2','V3','V4']; blockdraw=rng.choice(ids,size=(B,len(ids)),replace=True)
unique=np.array([len(set(b)) for b in blockdraw]); metric('G02 block','mean_distinct_blocks',unique.mean());metric('G02 block','theoretical_distinct_blocks',6*(1-(5/6)**6));metric('G02 block','min_distinct_blocks',unique.min())
plt.bar(np.arange(1,7),[np.sum(unique==u) for u in range(1,7)]);plt.xlabel('Distinct source blocks');plt.ylabel('Attempts');save(23,1,'Repeated source blocks are expected','999 independent draws of six block IDs with replacement; number of sampled copies is always six.')
inc=[];rank=[]; counts=[];g3idx={b:np.flatnonzero(g3.block==b) for b in ids}
for b in blockdraw:
 ix=np.concatenate([g3idx[x] for x in b]);z=g3.iloc[ix].copy(); z['copy']=np.repeat(np.arange(6),[len(g3idx[x]) for x in b]);X=np.column_stack([np.ones(len(z)),pd.get_dummies(z.trt).reindex(columns=sorted(g3.trt.unique()),fill_value=0).to_numpy()[:,1:],pd.get_dummies(z['copy']).to_numpy()[:,1:]]);inc.append(z.trt.nunique()==5);rank.append(np.linalg.matrix_rank(X)==10);counts.append(len(ix))
metric('G03 block','cell_support_attempts',sum(inc));metric('G03 block','full_rank_attempts',sum(rank));metric('G03 block','min_rows',min(counts));metric('G03 block','max_rows',max(counts));check('rank implies support',np.all(~np.array(rank)|np.array(inc)))
plt.hist(counts,bins=np.arange(min(counts)-.5,max(counts)+1.5),edgecolor='white');plt.xlabel('Rows in draw');plt.ylabel('Attempts');save(23,2,'Incomplete blocks change the row count','Six block copies in each G03 draw; a draw need not contain 25 rows.')
plt.bar(['All treatments present','Full additive design rank'],[sum(inc),sum(rank)]);plt.ylim(0,B*1.06);plt.ylabel('Attempts out of 999');save(23,3,'Support and estimability are distinct','Full rank refers to intercept, four treatment contrasts and five copy-block contrasts.')
# Mean of yield across all visits; stratified unit draws compared to invalid row IID.
y=g6.yield_t_ha.to_numpy();unitmeans=g6.groupby(['trt','plot']).yield_t_ha.mean();u=[];r=[]
for j in range(B):
 u.append(np.concatenate([rng.choice(a.to_numpy(),len(a),replace=True) for _,a in unitmeans.groupby(level=0)]).mean());r.append(rng.choice(y,len(y),replace=True).mean())
metric('G06','unit_stratified_mean_sd',np.std(u,ddof=1));metric('G06','row_iid_mean_sd',np.std(r,ddof=1));metric('G06','n_units',len(unitmeans));metric('G06','n_rows',len(y))
plt.hist(u,bins=24,alpha=.65,label='Unit, stratified');plt.hist(r,bins=24,alpha=.6,label='Row IID (contrast only)');plt.xlabel('Mean synthetic yield (t/ha)');plt.ylabel('Attempts');plt.legend();save(23,4,'The sampling unit changes uncertainty','A scalar mean illustrates dependence; row IID is not recommended for this design.')
plot=g6['plot'].unique()[0];sub=g6[g6['plot']==plot];plt.plot(sub.day,sub.yield_t_ha,'o-',label='Source plot');plt.plot(sub.day,sub.yield_t_ha,'x--',label='Duplicate copy');plt.xlabel('Day');plt.ylabel('Synthetic yield (t/ha)');plt.legend();save(23,5,'All visits travel with each sampled unit','Identical numeric values can occur in distinct resampled unit copies; their new identities differ.')
# Shared bootstrap geometry: 499 refits, correlation PCA. Generate exact tie example separately.
boot={}; cutoffs=np.linspace(.5,.7,21)
def geom(case,X,seed):
 R=np.random.default_rng(seed);X=np.asarray(X);e,A,Z=pca(X);p=X.shape[1];k=2;n=len(X);rec=[]
 def gaps(e):
  b=np.r_[(e[:-1]-e[1:])/np.maximum(e[:-1],np.finfo(float).tiny),np.inf];return np.minimum(np.r_[np.inf,b[:-1]],b),b
 ga,ba=gaps(e)
 for i in range(499):
  d=R.integers(n,size=n);ed,V,zd=pca(X[d]);gd,bd=gaps(ed);cost=np.abs(A[:,:k].T@V[:,:k]);rr,perm=linear_sum_assignment(-cost);sgn=np.sign(np.sum(A[:,:k]*V[:,perm],axis=0));sgn[sgn==0]=1;L=V[:,perm]*sgn;sim=np.clip(np.abs(np.sum(A[:,:k]*L,axis=0)),0,1);eligible=(ga[:k]>.05)&(gd[perm]>.05)&(sim>=.7)&(sim>0)
  sv=np.linalg.svd(A[:,:k].T@V[:,:k],compute_uv=False);ang=np.degrees(np.arccos(np.clip(sv,0,1)));boundary=(ba[:k]>.05)&(bd[:k]>.05)
  cont=100*L**2;h=(V[:,:k]**2*ed[:k]).sum(1);rawcrit=np.abs(L)*np.sqrt(ed[perm]);dist=np.sqrt(max(0,2*k-2*np.sum(sv**2)))
  rec.append((perm,sim,eligible,boundary,ang,dist,cont,h,rawcrit,ed[perm],L))
  check('orthogonality and sums '+case,np.allclose(L.T@L,np.eye(k)) and np.allclose(cont.sum(0),100) and np.all(h<=1+1e-8))
 data={key:np.array([x[j] for x in rec]) for j,key in enumerate(['perm','sim','eligible','boundary','angles','distance','contrib','h','crit','ev','L'])};data.update(e=e,A=A,Z=Z,case=case);return data
# Construct standardized fixed sample spectrum with Hadamard eigenvectors, fixed seed.
H=np.array([[1,1,1,1],[1,-1,1,-1],[1,1,-1,-1],[1,-1,-1,1]])/2
Q,_=np.linalg.qr(np.column_stack([np.ones(80),rng.normal(size=(80,4))]));
for label,lam,seed in [('separated',[2.4,.9,.5,.2],90724),('near_tie',[1.6,1.58,.6,.22],90725)]:
 X=Q[:,1:5]@np.diag(np.sqrt(np.array(lam)*79))@H.T; boot[label]=geom(label,X,seed)
 check('fixed spectrum '+label,np.allclose(boot[label]['e'],lam));d=boot[label];metric(label,'pc1_eligible',d['eligible'][:,0].sum());metric(label,'pc2_eligible',d['eligible'][:,1].sum());metric(label,'prefix2_eligible',d['boundary'][:,1].sum());metric(label,'joint_axis_eligible',d['eligible'].all(1).sum());metric(label,'pc1_median_angle_deg',np.median(np.degrees(np.arccos(d['sim'][:,0]))));metric(label,'plane_median_max_angle_deg',np.median(d['angles'][:,0]));metric(label,'permuted_attempts',np.sum(d['perm'][:,0]!=0))
boot['G07']=geom('G07',g7[['N_g_kg','P_g_kg','K_g_kg','Ca_g_kg','Mg_g_kg']],90726)
d=boot['G07'];metric('G07','joint_axis_eligible',d['eligible'].all(1).sum());metric('G07','pc1_eligible',d['eligible'][:,0].sum());metric('G07','prefix2_eligible',d['boundary'][:,1].sum())
# 24 plots
for label,d in boot.items():plt.plot(np.arange(1,len(d['e'])+1),d['e'],'o-',label=label)
plt.xlabel('Spectral rank');plt.ylabel('Eigenvalue');plt.legend();save(24,1,'Reference spectral separation','Separated and near-tied four-variable matrices have prescribed sample eigenvalues; G07 is a different five-variable matrix.')
plt.boxplot([np.degrees(np.arccos(boot[x]['sim'][:,0])) for x in ['separated','near_tie']],tick_labels=['Separated','Near tie']);plt.ylabel('Matched PC1 angle (degrees)');save(24,2,'Matching does not identify an ambiguous direction','499 draws per fixed matrix; angles use absolute matched inner products.')
plt.boxplot([boot[x]['angles'][:,0] for x in ['separated','near_tie']],tick_labels=['Separated','Near tie']);plt.ylabel('Largest principal angle (degrees)');save(24,3,'A leading plane can remain stable','Principal angles compare original leading spectral prefixes, not matched axes.')
X=np.arange(2);width=.34
for j,label in enumerate(['separated','near_tie']):
 d=boot[label];plt.bar(X+(j-.5)*width,[d['eligible'][:,0].mean(),d['boundary'][:,1].mean()],width,label=label)
plt.xticks(X,['PC1 eligible','Leading plane eligible']);plt.ylim(0,1.08);plt.ylabel('Fraction of all attempts');plt.legend();save(24,4,'Eligibility depends on the estimand','Reference and draw gap must exceed 0.05; matched axis similarity must be at least 0.7.')
# deterministic Procrustes
A=np.eye(3)[:,:2]; t=np.radians(35);Q0=np.array([[np.cos(t),-np.sin(t)],[np.sin(t),np.cos(t)]]);V=A@Q0;u,sv,vt=np.linalg.svd(V.T@A);Q=u@vt;C=Q.T@np.diag([2.,1.])@Q;check('Procrustes basis and covariance',np.allclose(V@Q,A) and np.allclose(np.linalg.eigvalsh(C),[1,2]) and abs(C[0,1])>.1);metric('rotation','offdiagonal_covariance',C[0,1]);plt.imshow(C,cmap='coolwarm');plt.colorbar(label='Score covariance');plt.xticks([0,1],['Rotated 1','Rotated 2']);plt.yticks([0,1],['Rotated 1','Rotated 2']);save(24,5,'Procrustes coordinates are not eigenaxes','Analytic rotation with eigenvalues 2 and 1; nonzero off-diagonal covariance is expected.')
# 25 conditional uncertainty; no nominal coverage assertions
names=['N','P','K','Ca','Mg'];d=boot['G07']; elig=d['eligible'][:,0]; sub=d['boundary'][:,1];ref=100*d['A'][:,0]**2;href=(d['A'][:,:2]**2*d['e'][:2]).sum(1)
def intervals(data,mask):return np.quantile(data[mask],[.025,.975],axis=0).T if mask.any() else np.full((data.shape[1],2),np.nan)
ci=intervals(d['contrib'][:,:,0],elig);hi=intervals(d['h'],sub)
for i,n in enumerate(names):
 for key,val in [('PC1_reference',ref[i]),('PC1_lower',ci[i,0]),('PC1_upper',ci[i,1]),('h2_reference',href[i]),('h2_lower',hi[i,0]),('h2_upper',hi[i,1])]:metric('G07 '+n,key,val)
plt.vlines(range(5),ci[:,0],ci[:,1]);plt.plot(range(5),ref,'o',label='Reference');plt.xticks(range(5),names);plt.ylabel('PC1 contribution (%)');plt.legend();save(25,1,'Conditional contribution percentiles','Type-7 equivalent empirical quantiles on eligible G07 draws; reference markers are not necessarily interval centers.')
plt.vlines(range(5),hi[:,0],hi[:,1]);plt.plot(range(5),href,'o',label='Reference');plt.xticks(range(5),names);plt.ylim(0,1.05);plt.ylabel('Leading-plane communality');plt.legend();save(25,2,'Joint captured variance is a separate target','G07 leading spectral prefix, conditioned on its boundary gap.')
plt.scatter(d['contrib'][elig,0,0],d['contrib'][elig,1,0],s=10,alpha=.5);plt.xlabel('N contribution (%)');plt.ylabel('P contribution (%)');save(25,3,'Variable contributions are dependent','Eligible G07 PC1 contributions share a fixed total of 100%; plotted points are bootstrap draws.')
plt.boxplot([boot[x]['h'][boot[x]['boundary'][:,1],0] for x in ['separated','near_tie']],tick_labels=['Separated','Near tie']);plt.ylabel('V1 leading-plane communality');save(25,4,'Communality remains defined under internal ties','Fixed-matrix reference; conditional draws, not coverage of a population parameter.')
plt.bar(['Attempted','PC1 eligible','Plane eligible'],[499,elig.sum(),sub.sum()]);plt.ylabel('Number of attempts');save(25,5,'Interval precision needs its denominator','G07 reference, no rejected draw is replaced.')
# 26: recomputed cutoffs, joint eligibility; strict eigenvector comparison.
records=[]
for label,d in boot.items():
 E=d['eligible'];common=E.all(1);L=np.abs(d['L']);ev=d['ev'];p=L.shape[1]
 for c in cutoffs:
  sel=L>c/np.sqrt(ev[:,None,:]);
  for j in range(p):
   for h in range(2):
    z=sel[E[:,h],j,h];records.append((label,j+1,c,'PC'+str(h+1),len(z),int(z.sum()),z.mean() if len(z) else np.nan))
   for rule in ['any','all']:
    z=(sel[common,j,:].any(1) if rule=='any' else sel[common,j,:].all(1));records.append((label,j+1,c,rule,len(z),int(z.sum()),z.mean() if len(z) else np.nan))
tab=pd.DataFrame(records,columns=['dataset','variable_index','cutoff','rule','n_eligible','n_selected','frequency']);tab.to_csv(O/'oc_frequency.csv',index=False)
check('monotone OC frequencies',all(np.all(np.diff(g.frequency.dropna().to_numpy())<=1e-12) for _,g in tab.groupby(['dataset','variable_index','rule'])))
d=boot['G07'];t=tab[(tab.dataset=='G07')&(tab.variable_index==2)];
for rule in ['PC1','PC2','any','all']:
 z=t[t.rule==rule];plt.plot(z.cutoff,z.frequency,'o-',ms=3,label=rule);metric('G07 P '+rule,'frequency_c50',z.frequency.iloc[0]);metric('G07 P '+rule,'frequency_c70',z.frequency.iloc[-1]);metric('G07 P '+rule,'n_eligible',z.n_eligible.iloc[0])
plt.ylim(-.03,1.03);plt.xlabel('Cutoff');plt.ylabel('Conditional frequency');plt.legend();save(26,1,'Cutoff sensitivity for one nutrient','G07 P, separate axis denominators and jointly eligible any/all rules.')
for h in range(2):
 vals=d['crit'][d['eligible'][:,h],1,h]-.6;plt.hist(vals,bins=24,alpha=.6,label=f'PC{h+1}')
plt.axvline(0,ls='--');plt.xlabel('Absolute correlation margin at cutoff 0.60');plt.ylabel('Eligible attempts');plt.legend();save(26,2,'Margins preserve distance from the decision boundary','Positive margins indicate strict selection, except for numerical boundary precision.')
for h in range(2):
 mask=d['eligible'][:,h];plt.scatter(d['ev'][mask,h],.6/np.sqrt(d['ev'][mask,h]),s=9,alpha=.5,label=f'PC{h+1}')
plt.xlabel('Matched draw eigenvalue');plt.ylabel('Eigenvector threshold');plt.legend();save(26,3,'The threshold is recomputed in every draw','At cutoff 0.60, larger eigenvalues imply smaller eigenvector thresholds.')
common=d['eligible'].all(1);sel=(np.abs(d['L'])>.6/np.sqrt(d['ev'][:,None,:]))[common,1,:];patterns=[((sel[:,0]==a)&(sel[:,1]==b)).sum() for a,b in [(0,0),(1,0),(0,1),(1,1)]];check('joint count conservation',sum(patterns)==common.sum());plt.bar(['Neither','PC1 only','PC2 only','Both'],patterns);plt.ylabel('Common eligible attempts');save(26,4,'Any/all are joint events','G07 P at cutoff 0.60; common denominator for the four mutually exclusive outcomes.')
counts=[]
for label in ['separated','near_tie','G07']:
 d=boot[label];counts.append([d['eligible'][:,0].sum(),d['eligible'][:,1].sum(),d['eligible'].all(1).sum()])
for j,k in enumerate(['PC1','PC2','Joint']):plt.bar(np.arange(3)+(j-1)*.24,np.array(counts)[:,j],.24,label=k)
plt.xticks(range(3),['Separated','Near tie','G07']);plt.ylabel('Eligible attempts (of 499)');plt.legend();save(26,5,'No eligible draws means no selection estimate','An undefined frequency must not be converted to zero selection.')
# source figure inventory and reproducible numerical output
pd.DataFrame(metrics).to_csv(O/'numeric_reference.csv',index=False);pd.DataFrame(inventory).to_csv(O/'figure_inventory.csv',index=False);(O/'numeric_checks.json').write_text(json.dumps(checks,indent=2));print(len(inventory),len(metrics),len(checks), 'checks passed');print(pd.DataFrame(metrics).to_string(index=False))
