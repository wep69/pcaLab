"""Independent Python teaching calculations. No R engine is executed.
Usage: python build_reference.py <pcaLab root> <output directory>.
"""
import os
os.environ['OPENBLAS_NUM_THREADS']='1';os.environ['OMP_NUM_THREADS']='1';os.environ['MKL_NUM_THREADS']='1'
import sys, pathlib, itertools, json, csv, hashlib
import numpy as np, pandas as pd, scipy
from scipy.spatial.distance import pdist,squareform,cdist
from scipy.cluster.hierarchy import linkage,cut_tree,dendrogram,cophenet
from scipy.special import xlogy
from sklearn.cluster import KMeans,DBSCAN
from sklearn.mixture import GaussianMixture
from sklearn.metrics import silhouette_score, silhouette_samples, adjusted_rand_score,calinski_harabasz_score,davies_bouldin_score,confusion_matrix
import sklearn
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
from matplotlib.ticker import MaxNLocator
P=pathlib.Path(sys.argv[1]); O=pathlib.Path(sys.argv[2]); D=P/'inst/validation/editorial09BR01/datasets'; F=O/'figuresR08'; F.mkdir(parents=True,exist_ok=True)
plt.rcParams.update({'font.family':'DejaVu Sans','font.size':10,'axes.spines.top':False,'axes.spines.right':False,'svg.fonttype':'none','figure.dpi':120,'svg.hashsalt':'pcaLab-R08'})
colors=['#0072B2','#D55E00','#009E73','#CC79A7','#E69F00','#56B4E9','#666666']; rng=np.random.default_rng(9082026)
figs=[];rows=[];checks={}; details={}; allparts={}
def read(g):
 d=pd.read_csv(D/f'{g}.csv'); x=d.filter(regex=r'^V\d+$').to_numpy(); return d,x

def pca(x,q,scale=True):
 z=x-x.mean(0); sd=x.std(0,ddof=1) if scale else np.ones(x.shape[1]); z=z/sd
 u,s,v=np.linalg.svd(z,full_matrices=False); return z,u[:,:q]*s[:q],s*s/(len(x)-1),v[:q].T

def add(chapter,case,method,**kw):
 rows.append(dict(chapter=chapter,case=case,method=method,**kw))

def save(ch,i,title,desc,fig):
 name=f'v{ch}_{i:02d}.svg'; fig.tight_layout(); fig.savefig(F/name,format='svg',bbox_inches='tight',metadata={'Date':None}); plt.close(fig); figs.append(dict(chapter=ch,number=i,file=name,title=title,description=desc))

def scatter(ax,x,g,title):
 for j,l in enumerate(sorted(set(g))):
  a=g==l; ax.scatter(x[a,0],x[a,1],s=20,alpha=.8,c='#777777' if l==-1 else colors[j%len(colors)],marker='x' if l==-1 else 'o',label='Noise' if l==-1 else f'Group {int(l)+1}')
 ax.set(xlabel='Coordinate 1',ylabel='Coordinate 2',title=title);ax.legend(fontsize=8,frameon=False)

def hier(z,k,method='ward',metric='euclidean'):
 L=linkage(z,method=method,metric=metric); return cut_tree(L,n_clusters=k).ravel(),L

def evaluate(z,g,truth=None,metric='euclidean',density=False):
 ix=g>=0; x=z[ix]; y=g[ix]; n=len(x);k=len(set(y)); r={'n':len(z),'grouped':n,'k':k,'coverage':n/len(z)}
 if 1<k<n:
  r['silhouette']=silhouette_score(x,y,metric=metric)
  dd=squareform(pdist(x,metric="cityblock" if metric=="manhattan" else metric)); groups=[np.flatnonzero(y==a) for a in np.unique(y)]; diam=max(dd[np.ix_(a,a)].max() for a in groups); sep=min(dd[np.ix_(a,b)].min() for a,b in itertools.combinations(groups,2));r['dunn']=sep/diam if diam>0 else np.nan
  if metric=='euclidean' and not density:r.update(ch=calinski_harabasz_score(x,y),db=davies_bouldin_score(x,y))
 if metric=='euclidean' and not density:r['wss']=sum(((x[y==j]-x[y==j].mean(0))**2).sum() for j in set(y))
 if truth is not None and n>=2:r['ari_truth']=adjusted_rand_score(truth[ix],y)
 return r

def km(z,k,seed=17): return KMeans(n_clusters=k,n_init=30,random_state=seed).fit_predict(z)

def pam(z,k,metric='euclidean'):
 # deterministic exhaustive best swaps after greedy BUILD; not a claim about R engine trajectory
 d=squareform(pdist(z,metric=metric)); m=[int(d.sum(1).argmin())]
 while len(m)<k:m.append(min((i for i in range(len(z)) if i not in m),key=lambda i:(np.min(d[:,m+[i]],axis=1).sum(),i)))
 for _ in range(100):
  old=d[:,m].min(1).sum(); cand=min(((d[:,m[:j]+[i]+m[j+1:]].min(1).sum(),j,i) for j in range(k) for i in range(len(z)) if i not in m),default=(old,0,m[0]))
  if cand[0]>=old-1e-10:break
  m[cand[1]]=cand[2]
 return d[:,m].argmin(1),m

def fuzzy(z,k,m,seed=42):
 rr=np.random.default_rng(seed); best=None
 for st in range(12):
  u=rr.dirichlet(np.ones(k),size=len(z));
  for it in range(500):
   a=u**m; c=(a.T@z)/a.sum(0)[:,None];d=cdist(z,c); new=np.zeros_like(u)
   zeros=d<1e-14; exact=zeros.any(1);new[exact]=zeros[exact]/zeros[exact].sum(1)[:,None]
   w=np.maximum(d[~exact],1e-14)**(-2/(m-1));new[~exact]=w/w.sum(1)[:,None]
   if np.max(np.abs(new-u))<1e-9:u=new;break
   u=new
  a=u**m;c=(a.T@z)/a.sum(0)[:,None];d=cdist(z,c); obj=(a*d*d).sum()
  if it<499 and (best is None or obj<best[0]):best=(obj,u,c,it+1)
 if best is None:raise RuntimeError('all fuzzy starts failed')
 return best

def softmetrics(u):
 k=u.shape[1];ent=-xlogy(u,u).sum(1);return dict(mean_entropy=ent.mean(),normalized_entropy=ent.mean()/np.log(k) if k>1 else 0,mean_ambiguity=(1-u.max(1)).mean(),pc=(u*u).sum()/len(u),mpc=(k*(u*u).sum()/len(u)-1)/(k-1) if k>1 else np.nan)

def heat(ax,a,title,vmin=0,vmax=1,cmap='viridis'):
 im=ax.imshow(a,vmin=vmin,vmax=vmax,cmap=cmap,aspect='auto',interpolation='nearest');ax.set_title(title);ax.set(xlabel='Observation index',ylabel='Observation index');plt.colorbar(im,ax=ax,shrink=.8)

G={g:read(g) for g in ['G02','G09','G10','G11','G12']}; S={g:pca(x,2)[1] for g,(d,x) in G.items()}; truth=G['G09'][0].truth.to_numpy(); z=S['G09']
# 27: hierarchical comparisons, explicit metrics and levels.
for g in ['G09','G10']:
 for name,met in [('ward','euclidean'),('average','euclidean'),('complete','euclidean'),('single','euclidean'),('weighted','euclidean'),('average','cityblock')]:
  y,L=hier(S[g],3,name,met);r=evaluate(S[g],y,truth if g=='G09' else None,metric='manhattan' if met=='cityblock' else met);r['cophenetic']=cophenet(L,pdist(S[g],met))[0];r['last_height']=L[-1,2];add(27,g,f'{name}/{met}',**r)
fig,ax=plt.subplots(figsize=(9,4)); y,L=hier(z,3); dendrogram(L,truncate_mode='lastp',p=20,ax=ax,color_threshold=L[-3,2]);ax.set(title='G09: Ward hierarchy (last 20 merged nodes)',xlabel='Leaf or collapsed node',ylabel='Ward height');save(27,1,'Ward hierarchy','Independent SciPy dendrogram; contracted nodes show counts, not individual labels.',fig)
fig,axs=plt.subplots(1,2,figsize=(10,4));
for ax,method in zip(axs,['ward','single']):y,L=hier(S['G10'],3,method);scatter(ax,S['G10'],y,method)
save(27,2,'Linkage under contamination','G10, fixed score plane, three groups; colors are local labels.',fig)
fig,ax=plt.subplots(figsize=(8,4));m=['ward','average','complete','single','weighted'];ax.plot(range(1,6),[next(r['cophenetic'] for r in rows if r['chapter']==27 and r['case']=='G09' and r['method']==i+'/euclidean') for i in m],marker='o');ax.set_xticks(range(1,6),m);ax.set(ylabel='Cophenetic correlation',title='G09: tree fidelity is linkage-dependent',ylim=(0,1.02));save(27,3,'Cophenetic fidelity','Pearson correlation of pairwise input and cophenetic distances.',fig)
d,x=G['G02']; means=d.groupby('trt',sort=True)[[f'V{i}' for i in range(1,5)]].mean();zm=pca(means.to_numpy(),2)[1];zi=S['G02'];
fig,axs=plt.subplots(1,2,figsize=(10,4));
for ax,a,t in [(axs[0],zi,'Individual plots'),(axs[1],zm,'Treatment means')]:
 y,L=hier(a,3);scatter(ax,a,y,t);add(27,'G02',t,**evaluate(a,y),cophenetic=cophenet(L,pdist(a))[0])
save(27,4,'Distinct clustering targets','Separate fitted score spaces; no cross-level label equivalence.',fig)
fig,ax=plt.subplots(figsize=(8,4));
for j,method in enumerate(m):L=linkage(z,method=method);ax.plot(np.arange(1,9),L[-8:,2],marker='.',label=method,color=colors[j]);
ax.set(title='G09: last eight merge heights',xlabel='Ordered final merge',ylabel='Linkage-specific height');ax.legend(frameon=False);save(27,5,'Merge height profiles','Heights compare within the same linkage; scales need not match between linkages.',fig)
checks['ward_inertia_identity']=bool(np.isclose(linkage(np.array([[0.],[2.]]),method='ward')[0,2]**2/2,2))
# 28: partition versus density; high-dimensional sensitivity.
for k in range(2,7):
 for name in ['kmeans','medoid']:
  y=km(z,k) if name=='kmeans' else pam(z,k)[0];add(28,'G09',f'{name} k={k}',**evaluate(z,y,truth))
fig,axs=plt.subplots(1,2,figsize=(10,4));
for ax,metric in zip(axs,['wss','silhouette']):
 for j,name in enumerate(['kmeans','medoid']):a=[r for r in rows if r['chapter']==28 and r['case']=='G09' and r['method'].startswith(name)];ax.plot(range(2,7),[r[metric] for r in a],marker='o',color=colors[j],label=name)
 ax.set(xlabel='k',ylabel=metric,title=f'G09: {metric}');ax.legend(frameon=False)
save(28,1,'Partition candidate curves','Medoid partitions evaluated with common Euclidean criteria, not their own objective.',fig)
fig,axs=plt.subplots(1,2,figsize=(10,4));scatter(axs[0],z,km(z,3),'K-means');scatter(axs[1],z,pam(z,3)[0],'Medoid swap');save(28,2,'Centroid and medoid partitions','Same geometry, three groups; independent algorithms.',fig)
for eps in [.15,.3,.45,.6,.9,1.2,1.8,2.4]:
 y=DBSCAN(eps=eps,min_samples=5).fit_predict(S['G10']);add(28,'G10',f'DBSCAN eps={eps}',**evaluate(S['G10'],y,density=True))
fig,ax=plt.subplots(figsize=(8,4));rr=[r for r in rows if r['chapter']==28 and r['case']=='G10'];es=[float(r['method'].split('=')[1]) for r in rr];ax.plot(es,[r['coverage'] for r in rr],marker='o',label='coverage');ax.plot(es,[r.get('silhouette',np.nan) for r in rr],marker='s',label='conditional silhouette');ax.set(xlabel='eps',ylabel='Fraction / silhouette',title='G10: coverage and conditional quality');ax.legend(frameon=False);save(28,3,'Density sensitivity','Noise excluded from silhouette; undefined metrics shown as gaps.',fig)
fig,axs=plt.subplots(1,2,figsize=(10,4));
for ax,eps in zip(axs,[.3,.9]):scatter(ax,S['G10'],DBSCAN(eps=eps,min_samples=5).fit_predict(S['G10']),f'eps={eps}')
save(28,4,'Noise and neighborhoods','G10: same minPts=5, different radii.',fig)
for q in [2,4,8,16,30]:
 a=pca(G['G12'][1],q)[1]; yy=km(a,3);r=evaluate(a,yy);r['median_distance']=float(np.median(pdist(a)));r['distance_cv']=float(pdist(a).std()/pdist(a).mean());add(28,'G12',f'q={q}',**r)
fig,axs=plt.subplots(1,2,figsize=(10,4));rr=[r for r in rows if r['chapter']==28 and r['case']=='G12'];qs=[2,4,8,16,30];axs[0].plot(qs,[r['silhouette'] for r in rr],marker='o');axs[0].set(xlabel='Retained axes',ylabel='Silhouette');axs[1].plot(qs,[r['median_distance'] for r in rr],marker='o');axs[1].set(xlabel='Retained axes',ylabel='Median Euclidean distance');fig.suptitle('G12: changing score dimension changes geometry');save(28,5,'High-dimensional sensitivity','32 observations, 80 variables; q varies within centered rank bound.',fig)
checks['noise_conditional']=all(r['grouped']<=r['n'] and np.isclose(r['coverage'],r['grouped']/r['n']) for r in rows if r['chapter']==28)
# 29: conditional Gaussian and fuzzy membership; independent engines.
soft={}
for g in ['G09','G11','G10']:
 a=S[g]; gm=GaussianMixture(n_components=3,covariance_type='full',n_init=15,random_state=19,reg_covar=1e-6).fit(a);u=gm.predict_proba(a);soft[g,'GMM']=u;add(29,g,'GMM full k=3',**softmetrics(u),bic_max=-gm.bic(a),loglik=gm.score(a)*len(a),converged=int(gm.converged_),hard_k=len(set(u.argmax(1))))
 for mf in [1.5,2,2.5,3]:
  obj,uf,c,it=fuzzy(a,3,mf);soft[g,f'fuzzy {mf}']=uf;xb=obj/(len(a)*min(pdist(c)**2));add(29,g,f'fuzzy m={mf}',**softmetrics(uf),objective=obj,xie_beni=xb,iterations=it,hard_k=len(set(uf.argmax(1))))
fig,axs=plt.subplots(1,2,figsize=(10,4));
for ax,name in zip(axs,['GMM','fuzzy 2']):
 u=soft['G09',name];order=np.lexsort((-u.max(1),u.argmax(1)));ax.imshow(u[order].T,aspect='auto',vmin=0,vmax=1,cmap='viridis');ax.set(title=name,xlabel='Rows sorted by local hard class',ylabel='Component');ax.set_yticks(range(3),[1,2,3]);
save(29,1,'Soft membership maps','Gaussian posterior vs fuzzy degree; separate order and labels.',fig)
fig,axs=plt.subplots(1,2,figsize=(10,4));
for ax,name in zip(axs,['GMM','fuzzy 2']):
 u=soft['G11',name];im=ax.scatter(*S['G11'].T,c=-xlogy(u,u).sum(1)/np.log(3),vmin=0,vmax=1,cmap='viridis');ax.set(title=name,xlabel='PC1 score',ylabel='PC2 score');fig.colorbar(im,ax=ax,label='Normalized entropy')
save(29,2,'Ambiguity in near-tie geometry','G11: entropy is conditional on different membership definitions.',fig)
fig,ax=plt.subplots(figsize=(8,4));
for j,g in enumerate(['G09','G11','G10']):rr=[r for r in rows if r['chapter']==29 and r['case']==g and r['method'].startswith('fuzzy')];ax.plot([1.5,2,2.5,3],[r['normalized_entropy'] for r in rr],marker='o',color=colors[j],label=g)
ax.set(xlabel='Fuzzifier m',ylabel='Mean normalized entropy',title='Fuzzifier sensitivity');ax.legend(frameon=False);save(29,3,'Fuzzifier sensitivity','Independent fitted centers vary with m.',fig)
fig,axs=plt.subplots(1,2,figsize=(10,4));
for ax,name in zip(axs,['GMM','fuzzy 2']):
 u=soft['G10',name];im=ax.scatter(*S['G10'].T,c=1-u.max(1),cmap='viridis',vmin=0,vmax=1);ax.set(title=name,xlabel='PC1 score',ylabel='PC2 score');fig.colorbar(im,ax=ax,label='1 − maximum membership')
save(29,4,'Ambiguity and contamination','A confidently assigned extreme may remain a diagnostic concern.',fig)
fig,ax=plt.subplots(figsize=(8,4));u=soft['G11','fuzzy 2'];o=np.argsort(u.max(1));ax.plot(np.arange(len(o))+1,u[o].max(1),label='Maximum');ax.plot(np.arange(len(o))+1,np.sort(u[o],axis=1)[:,-1]-np.sort(u[o],axis=1)[:,-2],label='Margin');ax.set(xlabel='Rows ordered by maximum degree',ylabel='Degree',title='G11: maximum and margin');ax.legend(frameon=False);save(29,5,'Decision ambiguity','Maximum and difference of top two memberships answer different questions.',fig)
checks['soft_rows']=all(np.allclose(u.sum(1),1) and np.min(u)>=0 and np.max(u)<=1+1e-12 for u in soft.values())
# 30: validation, known vs unknown truth, noise policy.
for g in ['G09','G10','G11']:
 a=S[g]; candidates={**{f'kmeans{k}':km(a,k) for k in [2,3,4,5]},'Ward3':hier(a,3)[0],'average3':hier(a,3,'average')[0],**{f'DBSCAN{e}':DBSCAN(eps=e,min_samples=5).fit_predict(a) for e in [.3,.6,1.2]}}
 allparts[g]=candidates
 for name,y in candidates.items():add(30,g,name,**evaluate(a,y,truth if g=='G09' else None,density=name.startswith('DBSCAN')))
fig,ax=plt.subplots(figsize=(8,5));rr=[r for r in rows if r['chapter']==30 and r['case']=='G09' and 'silhouette' in r];
for r in rr:ax.scatter(r['silhouette'],r['ari_truth'],s=40,alpha=.8);ax.annotate(r['method'],(r['silhouette'],r['ari_truth']),fontsize=8,xytext=(3,4),textcoords='offset points')
ax.set(xlabel='Silhouette (conditional for density)',ylabel='ARI versus generating labels (conditional for density)',title='G09: external and internal validation');save(30,1,'External versus internal criteria','ARI uses generating labels only for synthetic G09; coverage accompanies density metrics.',fig)
fig,ax=plt.subplots(figsize=(6,5));a=confusion_matrix(truth,allparts['G09']['kmeans3']+1);im=ax.imshow(a,cmap='Blues');
for i,j in itertools.product(range(a.shape[0]),range(a.shape[1])):ax.text(j,i,str(a[i,j]),ha='center',va='center',color='white' if a[i,j]>a.max()/2 else 'black');
ax.set(xlabel='Fitted label',ylabel='Generating label',title='G09: contingency, k-means k=3');ax.set_xticks(range(3),range(1,4));ax.set_yticks(range(3),range(1,4));fig.colorbar(im,ax=ax);save(30,2,'Contingency table','Permutation of fitted labels changes columns, not ARI.',fig)
fig,ax=plt.subplots(figsize=(8,4));rr=[r for r in rows if r['chapter']==30 and r['case']=='G10' and r['method'].startswith('DBSCAN')];i=np.arange(len(rr));ax.bar(i-.18,[r['coverage'] for r in rr],.36,label='Coverage');ax.bar(i+.18,[r.get('silhouette',np.nan) for r in rr],.36,label='Conditional silhouette');ax.set_xticks(i,[r['method'] for r in rr]);ax.legend(frameon=False);ax.set(title='G10: conditioning can hide unassigned rows',ylabel='Value');save(30,3,'Coverage and silhouette','No ordinary cluster assigned to noise; undefined values omitted.',fig)
fig,axs=plt.subplots(1,2,figsize=(10,4));rr=[r for r in rows if r['chapter']==30 and r['case']=='G11' and r['method'].startswith('kmeans')];
for ax,keys in zip(axs,[['silhouette'],['ch']]):ax.plot(range(2,6),[r[keys[0]] for r in rr],marker='o');ax.set(xlabel='k',ylabel=keys[0]);
fig.suptitle('G11: candidate-dependent internal criteria');save(30,4,'Criteria disagreement','No generating cluster truth is available for this covariance fixture.',fig)
def vi(a,b):
 _,ai=np.unique(a,return_inverse=True);_,bi=np.unique(b,return_inverse=True);c=np.zeros((max(ai)+1,max(bi)+1));np.add.at(c,(ai,bi),1);p=c/c.sum();px=p.sum(1);py=p.sum(0);idx=p>0;mi=(p[idx]*np.log(p[idx]/(px[:,None]*py[None,:])[idx])).sum();return float(-xlogy(px,px).sum()-xlogy(py,py).sum()-2*mi)
ns=['kmeans2','kmeans3','kmeans4','Ward3','average3'];a=np.array([[adjusted_rand_score(allparts['G11'][i],allparts['G11'][j]) for j in ns] for i in ns]);fig,ax=plt.subplots(figsize=(7,5));heat(ax,a,'G11: ARI among complete partitions',-1,1,'coolwarm');ax.set_xticks(range(len(ns)),ns,rotation=35,ha='right');ax.set_yticks(range(len(ns)),ns);ax.set(xlabel='Candidate partition',ylabel='Candidate partition');save(30,5,'Agreement among candidates','Agreement is symmetric and invariant to label renumbering.',fig)
checks['agreement_invariance']=bool(np.isclose(adjusted_rand_score([1,1,2,2],[2,2,1,1]),1) and np.isclose(vi([1,1,2,2],[2,2,1,1]),0) and np.allclose(a,a.T))
# 31: independent bootstrap maps, no retry, pair eligibility; labels 0 noise, NaN unavailable.
def consensus(p,reference,min_count=1,present=None):
 n,B=p.shape;group=(p>0)&np.isfinite(p);avail=np.isfinite(p);present=avail if present is None else present;gp=group.astype(int)@group.astype(int).T;av=avail.astype(int)@avail.astype(int).T;pr=present.astype(int)@present.astype(int).T;co=np.zeros((n,n),int);ari=[];jac=[];coverage=[]
 for b in range(B):
  v=p[:,b];i=np.flatnonzero(group[:,b]);co[np.ix_(i,i)]+=(v[i,None]==v[i][None,:]);j=i[reference[i]>0];ari.append(adjusted_rand_score(reference[j],v[j]) if len(j)>=2 else np.nan);coverage.append(group[:,b].sum()/avail[:,b].sum() if avail[:,b].sum() else np.nan);jj=[]
  for l in sorted(set(reference)-{0}):
   r=set(np.flatnonzero((reference==l)&avail[:,b]));cs=[set(np.flatnonzero(v==g)) for g in set(v[i])];jj.append(max([len(r&c)/len(r|c) for c in cs],default=0) if r else np.nan)
  jac.append(jj)
 c=np.full((n,n),np.nan);np.divide(co,gp,out=c,where=gp>=min_count);return c,gp,co,av,pr,np.asarray(ari),np.asarray(jac),np.asarray(coverage)

def bootrows(g,mode,B=80):
 x=G[g][1];base=S[g];N=len(x);ref=km(base,3)+1 if g!='G10' else DBSCAN(eps=.6,min_samples=5).fit_predict(base)+1;p=np.full((N,B),np.nan);present=np.zeros((N,B),bool);fail=0;conf=0
 rr=np.random.default_rng(31008)
 for b in range(B):
  i=rr.integers(N,size=N);z=pca(x[i],2)[1] if mode=='refit' else base[i];
  try:y=km(z,3,seed=b)+1 if g!='G10' else DBSCAN(eps=.6,min_samples=5).fit_predict(z)+1
  except ValueError:fail+=1;continue
  for j in np.unique(i):
   present[j,b]=True;v=np.unique(y[i==j]);
   if len(v)==1:p[j,b]=v[0]
   else:conf+=1
 return p,present,ref,fail,conf

def bootblock(B=80):
 d,x=G['G02'];cols=[f'V{i}' for i in range(1,5)];ts=sorted(d.trt.unique());blocks=sorted(d.block.unique());base=pca(d.groupby('trt')[cols].mean().loc[ts].to_numpy(),2)[1];ref=hier(base,3)[0]+1;p=np.full((len(ts),B),np.nan);present=np.zeros_like(p,dtype=bool);rr=np.random.default_rng(31009);fail=0
 for b in range(B):
  a=pd.concat([d[d.block==v] for v in rr.choice(blocks,len(blocks),replace=True)]);xx=a.groupby('trt')[cols].mean().loc[ts].to_numpy()
  try:z=pca(xx,2)[1];p[:,b]=hier(z,3)[0]+1;present[:,b]=True
  except (ValueError,np.linalg.LinAlgError):fail+=1
 return p,present,ref,fail,0
bo={}
for g,mode in [('G09','fixed'),('G09','refit'),('G02','block means'),('G10','refit')]:
 p,pr,ref,fail,conf=bootblock() if g=='G02' else bootrows(g,mode);c,gp,co,av,pres,ar,ja,cv=consensus(p,ref,5,pr);bo[g,mode]=(c,gp,co,av,pres,ar,ja,cv,p,ref);off=np.triu_indices(len(ref),1);add(31,g,mode,attempts=p.shape[1],failed=fail,conflicts=conf,pair_support_min=int(gp[off].min()),pair_support_median=float(np.median(gp[off])),pair_support_max=int(gp[off].max()),fraction_pairs_supported=float(np.isfinite(c[off]).mean()),mean_ari=float(np.nanmean(ar)),mean_jaccard=float(np.nanmean(ja)),mean_coverage=float(np.nanmean(cv)))
 key=f'{g}_{mode.replace(" ","_")}'
 ids=sorted(G[g][0].trt.unique()) if g=='G02' else list(G[g][0].observation_id)
 attempts=[f'draw_{i+1:03d}' for i in range(p.shape[1])]
 for label,matrix in [('partitions',p),('presence',pr.astype(int))]:pd.DataFrame(matrix,index=ids,columns=attempts).to_csv(O/f'{label}_{key}.csv',index_label='identity')
 for label,matrix in [('support',gp),('coassigned',co),('available',av),('sampled',pres),('consensus',c)]:pd.DataFrame(matrix,index=ids,columns=ids).to_csv(O/f'{label}_{key}.csv',index_label='identity')
 pd.DataFrame({'identity':ids,'reference_label':ref}).to_csv(O/f'reference_labels_{key}.csv',index=False)
 pd.DataFrame({'attempt':attempts,'n_present':pr.sum(0),'n_available':np.isfinite(p).sum(0),'n_grouped':(p>0).sum(0),'coverage':cv,'ari':ar}).to_csv(O/f'ledger_{key}.csv',index=False)
 checks[f'{g}_{mode}_counts']=bool(np.all(co<=gp) and np.all(gp<=av) and np.all(av<=pres) and np.nanmin(c)>=0 and np.nanmax(c)<=1 and np.allclose(c,c.T,equal_nan=True))
fig,axs=plt.subplots(1,2,figsize=(10,4));
for ax,mode in zip(axs,['fixed','refit']):c,*_=bo['G09',mode];heat(ax,c,mode)
save(31,1,'Fixed geometry and PCA refitting','G09, independent row bootstrap, 80 attempts each, min pair count 5.',fig)
fig,ax=plt.subplots(figsize=(7,5));c,gp,*_=bo['G09','refit'];heat(ax,gp,'G09: jointly grouped counts',0,80);save(31,2,'Pair eligibility counts','Support differs by pair even for complete data.',fig)
fig,axs=plt.subplots(1,2,figsize=(10,4));c,gp,*_=bo['G02','block means'];heat(axs[0],c,'Mean profile consensus');heat(axs[1],gp,'Joint support',0,80);save(31,3,'Whole-block resampling','G02: five treatment profiles reconstructed from resampled blocks.',fig)
fig,ax=plt.subplots(figsize=(8,4));
for j,key in enumerate([('G09','fixed'),('G09','refit'),('G02','block means'),('G10','refit')]):ja=bo[key][6];means=np.nanmean(ja,axis=0);ax.scatter(np.arange(len(means))+1+j*.07,means,label=' '.join(key),color=colors[j]);
ax.set(title='Reference-group Jaccard stability',xlabel='Local reference group',ylabel='Mean best Jaccard',ylim=(0,1.05));ax.legend(frameon=False);save(31,4,'Groupwise Jaccard','Group identities are local to the case; not directly matched across cases.',fig)
fig,axs=plt.subplots(1,2,figsize=(10,4));c,gp,co,av,pres,ar,ja,cv,p,ref=bo['G10','refit'];heat(axs[0],c,'Conditional coassociation');heat(axs[1],gp,'Joint positive-label support',0,80);save(31,5,'Noise-rich consensus','G10: undefined cells remain blank, not zero; density labels mapped back to sampled IDs.',fig)
# Exact check with noise and absence.
p=np.array([[1,1,2],[1,2,2],[2,2,1],[0,1,np.nan]]);c,gp,co,av,pr,*_=consensus(p,np.array([1,1,2,0]));checks['exact_pair_denominator']=bool(np.isclose(c[0,1],2/3) and gp[0,3]==1 and c[0,3]==1 and co[0,3]==1)
checks['all_25_figures']=len(figs)==25;assert all(checks.values()),checks
pd.DataFrame(rows).to_csv(O/'numeric_reference.csv',index=False,float_format='%.12g');pd.DataFrame(figs).to_csv(O/'figure_inventory.csv',index=False);(O/'numeric_checks.json').write_text(json.dumps(checks,indent=2));(O/'reference_environment.json').write_text(json.dumps(dict(python=sys.version,numpy=np.__version__,scipy=scipy.__version__,sklearn=sklearn.__version__,matplotlib=matplotlib.__version__,pandas=pd.__version__,input_hashes={g:hashlib.sha256((D/f'{g}.csv').read_bytes()).hexdigest() for g in G}),indent=2));print(len(rows),'reference rows',len(figs),'figures',len(checks),'checks')
