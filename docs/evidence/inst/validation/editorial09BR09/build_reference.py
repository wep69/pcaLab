"""Independent Python illustrations for R09; not executions of pcaLab. Run with package source path and output directory."""
import sys, pathlib, json
import numpy as np, pandas as pd
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
from scipy.cluster.hierarchy import linkage, fcluster, leaves_list
from scipy.spatial import ConvexHull
from scipy.optimize import linear_sum_assignment
from scipy.stats import chi2
from sklearn.cluster import DBSCAN
from sklearn.metrics import silhouette_samples
P=pathlib.Path(sys.argv[1]); O=pathlib.Path(sys.argv[2]); O.mkdir(parents=True,exist_ok=True); F=O/'figuresR09';F.mkdir(exist_ok=True); D=O/'data';D.mkdir(exist_ok=True)
G=P/'inst/validation/editorial09BR01/datasets'; B=P/'inst/validation/editorial09BR08'
plt.rcParams.update({'font.size':10,'axes.spines.top':False,'axes.spines.right':False,'svg.fonttype':'none','figure.dpi':120,'axes.titleweight':'bold'})
colors=['#0072B2','#D55E00','#009E73','#CC79A7','#E69F00','#56B4E9']; entries=[]; checks={}; stats=[]
def read(g):return pd.read_csv(G/(g+'.csv'))
def vars(d):return [c for c in d if c.startswith('V') and c[1:].isdigit()]
def pca(X):
 X=np.array(X,float); mu=X.mean(0); sd=X.std(0,ddof=1); Z=(X-mu)/sd; _,s,Vt=np.linalg.svd(Z,full_matrices=False); V=Vt.T; sg=np.sign(V[np.argmax(abs(V),axis=0),np.arange(V.shape[1])]);V*=np.where(sg==0,1,sg);lam=s*s/(len(X)-1);return mu,sd,V,lam,Z@V
def put(ch,n,title,desc,fig,df):
 name=f'R09-{ch}-{n:02d}'; fig.suptitle(title,fontsize=13,y=.995);fig.tight_layout(rect=[0,0,1,.95]);fig.savefig(F/(name+'.svg'),bbox_inches='tight');plt.close(fig);df.to_csv(D/(name+'.csv'),index=False);entries.append(dict(chapter=ch,figure=n,file=name+'.svg',data='data/'+name+'.csv',title=title,description=desc))
def stat(ch,case,metric,val):stats.append(dict(chapter=ch,case=case,metric=metric,value=float(val)))
def score_axes(ax,lam):ax.set(xlabel=f'PC1 ({100*lam[0]/lam.sum():.1f}%)',ylabel=f'PC2 ({100*lam[1]/lam.sum():.1f}%)');ax.set_aspect('equal',adjustable='datalim');ax.axhline(0,color='.8',lw=.7);ax.axvline(0,color='.8',lw=.7)
def plot_profiles(ax,d,S,prof,lev,lam,links=True):
 for i,t in enumerate(lev):
  ix=d.trt.eq(t).to_numpy(); col=colors[i];ax.scatter(*S[ix,:2].T,s=23,color=col,alpha=.75,label=t);ax.scatter(*prof[i,:2],marker='D',s=63,facecolors='white',edgecolors=col,linewidths=1.7,zorder=4)
  if links:
   for row in S[ix]:ax.plot([row[0],prof[i,0]],[row[1],prof[i,1]],color=col,lw=.6,alpha=.35)
 score_axes(ax,lam)
# 32 experimental score geometry
for g in ['G02','G03']:
 d=read(g); vs=vars(d); X=d[vs].to_numpy(); lev=sorted(d.trt.unique());M=d.groupby('trt')[vs].mean().loc[lev].to_numpy()
 if g=='G02':
  a=pca(X);m=pca(M);fig,axs=plt.subplots(1,2,figsize=(10,4.7)); rows=[]
  for ax,f,label in zip(axs,[a,m],['Observation fit','Mean-profile fit']):
   mu,sd,V,lam,S=f;obs=((X-mu)/sd)@V;prof=((M-mu)/sd)@V;plot_profiles(ax,d,obs,prof,lev,lam);ax.set_title(label);rows.extend([dict(panel=label,id=id,role='active observation' if label.startswith('Observation') else 'supplementary observation',treatment=t,PC1=x,PC2=y) for id,t,(x,y) in zip(d.observation_id,d.trt,obs[:,:2])]);rows.extend([dict(panel=label,id=t,role='supplementary profile' if label.startswith('Observation') else 'active profile',treatment=t,PC1=x,PC2=y) for t,(x,y) in zip(lev,prof[:,:2])]);stat(32,label,'PC1+PC2 percent',100*lam[:2].sum()/lam.sum())
  axs[0].legend(title='Treatment',loc='best',fontsize=8);put(32,1,'Same trial, different active geometry','G02 circles are rows, diamonds are means. Each panel uses its own fitted scaling, axes and variance denominator.',fig,pd.DataFrame(rows));checks['affine mean projection']=bool(np.allclose(m[4],((M-m[0])/m[1])@m[2]))
  mu,sd,V,lam,S=a;fig,ax=plt.subplots(figsize=(7,5)); rr=[]
  for i,t in enumerate(lev):
   y=S[d.trt.eq(t),:2];c=y.mean(0);h=ConvexHull(y);path=y[np.r_[h.vertices,h.vertices[0]]];ax.plot(*path.T,color=colors[i],lw=1.1);ax.scatter(*y.T,color=colors[i],s=25,label=t);e,u=np.linalg.eigh(np.cov(y,rowvar=False));theta=np.linspace(0,2*np.pi,100);ell=c+(np.column_stack([np.cos(theta),np.sin(theta)])*np.sqrt(e*chi2.ppf(.95,2)))@u.T;ax.plot(*ell.T,color=colors[i],ls='--',lw=1);rr.extend(dict(trt=t,region=typ,vertex=k,PC1=x,PC2=y) for typ,arr in [('hull',path),('ellipse',ell)] for k,(x,y) in enumerate(arr));stat(32,t,'hull area',h.volume)
  score_axes(ax,lam);ax.legend(ncol=2,fontsize=8);put(32,2,'Observed hulls and descriptive 95% ellipses','G02 individual scores. Solid hulls; dashed covariance ellipses with nominal Gaussian content, not confidence regions.',fig,pd.DataFrame(rr))
 else:
  # additive fixed effects, equal block marginal weighting
  bl=sorted(d.block.unique());A=np.column_stack([np.ones(len(d)),pd.get_dummies(d.trt).reindex(columns=lev[1:],fill_value=0).to_numpy(),pd.get_dummies(d.block).reindex(columns=bl[1:],fill_value=0).to_numpy()]).astype(float);coef=np.linalg.lstsq(A,X,rcond=None)[0];new=np.array([[1]+[int(t==z) for z in lev[1:]]+[int(b==z) for z in bl[1:]] for t in lev for b in bl],float);adj=(new@coef).reshape(len(lev),len(bl),len(vs)).mean(1);mu,sd,V,lam,S=pca(adj);obs=((X-mu)/sd)@V;raw=((M-mu)/sd)@V;fig,ax=plt.subplots(figsize=(7,5));plot_profiles(ax,d,obs,S,lev,lam,False);ax.scatter(*raw[:,:2].T,marker='x',color='black',label='Projected raw means');
  for i,t in enumerate(lev):ax.annotate(t,S[i,:2],xytext=(4,5),textcoords='offset points');ax.plot([S[i,0],raw[i,0]],[S[i,1],raw[i,1]],color='black',ls=':',lw=1);stat(32,t,'raw-adjusted distance in retained geometry',np.linalg.norm(S[i,:2]-raw[i,:2]))
  ax.legend(fontsize=8,ncol=2);rows=[dict(id=id,role='supplementary raw observation',trt=t,PC1=x,PC2=y) for id,t,(x,y) in zip(d.observation_id,d.trt,obs[:,:2])]+[dict(id=t,role=role,trt=t,PC1=x,PC2=y) for role,arr in [('active adjusted profile',S),('supplementary raw mean',raw)] for t,(x,y) in zip(lev,arr[:,:2])];put(32,3,'Incomplete blocks: adjusted profiles and raw projections','G03: equal-block marginal means from full-rank additive fixed model; crosses are raw means projected into adjusted axes.',fig,pd.DataFrame(rows));checks['full rank incomplete design']=bool(np.linalg.matrix_rank(A)==A.shape[1])
d=read('G06');vs=['yield_t_ha','height_cm','leaf_N_g_kg','leaf_P_g_kg'];mu,sd,V,lam,S=pca(d[vs]);fig,ax=plt.subplots(figsize=(8,5));rows=d[['observation_id','trt','plot','day']].copy();rows[['PC1','PC2']]=S[:,:2]
for i,(t,z) in enumerate(rows.groupby('trt')):
 for j,(unit,u) in enumerate(z.groupby('plot')):
  u=u.sort_values('day');ax.plot(u.PC1,u.PC2,color=colors[i],alpha=.65,lw=1,label=t if j==0 else None);ax.scatter(u.PC1,u.PC2,color=colors[i],s=20);ax.scatter(u.PC1.iloc[0],u.PC2.iloc[0],marker='s',facecolors='white',edgecolors=colors[i],s=45);ax.scatter(u.PC1.iloc[-1],u.PC2.iloc[-1],marker='^',color=colors[i],s=45)
score_axes(ax,lam);ax.legend();put(32,4,'Repeated observations: plot-specific trajectories','G06, squares mark first occasion and triangles mark last. Lines connect observed times in the same plot.',fig,rows);stat(32,'G06','segments',sum(len(z)-1 for _,z in rows.groupby('plot')));checks['unique occasions']=not d.duplicated(['plot','day']).any()
d=read('G01');vs=['yield_t_ha','height_cm','leaf_N_g_kg','leaf_P_g_kg'];X=d[vs].to_numpy();M=d.groupby('trt')[vs].mean();mu,sd,V,lam,S=pca(np.log1p(X));Pmean=((np.log1p(M.to_numpy())-mu)/sd)@V;cent=pd.DataFrame(S,index=d.trt).groupby(level=0).mean().loc[M.index].to_numpy();fig,ax=plt.subplots(figsize=(7,5));
for i,t in enumerate(M.index):ax.scatter(*Pmean[i,:2],marker='D',color=colors[i]);ax.scatter(*cent[i,:2],marker='x',color=colors[i]);ax.plot([Pmean[i,0],cent[i,0]],[Pmean[i,1],cent[i,1]],color=colors[i]);ax.annotate(t,cent[i,:2],xytext=(3,4),textcoords='offset points');stat(32,t,'nonlinear projection-centroid gap',np.linalg.norm(Pmean[i,:2]-cent[i,:2]))
score_axes(ax,lam); inset=ax.inset_axes([.08,.57,.40,.36]); dif=Pmean-cent;
for i,t in enumerate(M.index):
 inset.scatter(*dif[i,:2],color=colors[i],marker='D',s=28);inset.annotate(t,dif[i,:2],xytext=(3,2),textcoords='offset points',fontsize=7)
inset.axhline(0,color='.6',lw=.6);inset.axvline(0,color='.6',lw=.6);inset.set_title('Projected mean minus centroid',fontsize=8);inset.tick_params(labelsize=7);put(32,5,'Nonlinear preprocessing changes the centroid identity','G01 log1p PCA; diamonds: transformed original means; crosses: means of transformed projected rows. Connecting lines are differences, not uncertainty.',fig,pd.DataFrame([dict(trt=t,role=role,PC1=x,PC2=y) for role,arr in [('projected mean',Pmean),('score centroid',cent)] for t,(x,y) in zip(M.index,arr[:,:2])]))
# 33 cluster graphics
q=read('G09');mu,sd,V,lam,S=pca(q[vars(q)]);s=S[:,:2];tree=linkage(s,method='ward');lab=fcluster(tree,3,criterion='maxclust');fig,ax=plt.subplots(figsize=(7,5));
for i,t in enumerate(sorted(set(lab))):
 y=s[lab==t];ax.scatter(*y.T,color=colors[i],s=23,label=f'Cluster {t}');h=ConvexHull(y);path=y[np.r_[h.vertices,h.vertices[0]]];ax.plot(*path.T,color=colors[i]);ax.scatter(*y.mean(0),marker='D',color=colors[i],edgecolor='black',s=65)
score_axes(ax,lam);ax.legend();put(33,1,'Ward groups in the fitted score space','G09 standardized PCA, Ward clustering on PC1–PC2, k=3; hulls are descriptive.',fig,pd.DataFrame(dict(id=q.observation_id,cluster=lab,PC1=s[:,0],PC2=s[:,1])))
sil=silhouette_samples(s,lab);fig,ax=plt.subplots(figsize=(7,5));rows=[];pos=0
for i,t in enumerate(sorted(set(lab))):
 ix=np.where(lab==t)[0];ix=ix[np.argsort(sil[ix])];p=np.arange(pos,pos+len(ix));ax.barh(p,sil[ix],height=.85,color=colors[i]);rows.extend(dict(id=q.observation_id[j],cluster=t,width=sil[j],position=k) for j,k in zip(ix,p));pos+=len(ix)+3
ax.axvline(sil.mean(),ls='--',color='black',label=f'Mean {sil.mean():.3f}');ax.set(xlabel='Silhouette width',ylabel='Ordered observations',xlim=(-1,1));ax.legend();put(33,2,'Silhouettes expose ambiguous observations','G09, same Ward result and same Euclidean metric. A negative width is a diagnostic, not automatic exclusion.',fig,pd.DataFrame(rows));stat(33,'G09 Ward','mean silhouette',sil.mean());stat(33,'G09 Ward','negative silhouettes',(sil<0).sum())
d=read('G10');mu,sd,V,lam,S=pca(d[vars(d)]);s=S[:,:2];fig,axs=plt.subplots(1,2,figsize=(10,4.8));rows=[]
for ax,eps in zip(axs,[.35,.65]):
 lab=DBSCAN(eps=eps,min_samples=5).fit_predict(s);cov=(lab>=0).mean();
 for j in sorted(set(lab)):
  ix=lab==j;ax.scatter(*s[ix].T,s=23,color='.55' if j<0 else colors[j%len(colors)],marker='x' if j<0 else 'o',label='Noise' if j<0 else f'Group {j+1}')
 score_axes(ax,lam);ax.set_title(f'eps={eps:g}; coverage={cov:.1%}');ax.legend(fontsize=7,loc='upper right');rows.extend(dict(id=id,eps=eps,cluster=int(j+1),PC1=x,PC2=y) for id,j,(x,y) in zip(d.observation_id,lab,s));stat(33,f'G10 eps={eps}','coverage',cov);stat(33,f'G10 eps={eps}','groups',len(set(lab)-{-1}))
put(33,3,'Density labels change with neighbourhood radius','G10, same PCA coordinates and min_samples=5. Noise shown by crosses; cluster label 0 in CSV denotes noise.',fig,pd.DataFrame(rows))
for n,kind in [(4,'consensus'),(5,'support')]:
 C=pd.read_csv(B/f'{kind}_G09_refit.csv',index_col=0);C=C.loc[q.observation_id,q.observation_id];order=np.argsort(q.truth.to_numpy(),kind='stable');A=C.to_numpy()[np.ix_(order,order)];fig,ax=plt.subplots(figsize=(6.5,5.5));cm=plt.get_cmap('viridis').copy();cm.set_bad('#c6c6c6');im=ax.imshow(A,vmin=0,vmax=1 if kind=='consensus' else 80,cmap=cm,interpolation='nearest');fig.colorbar(im,ax=ax,label='Coassociation fraction' if kind=='consensus' else 'Jointly grouped attempts');ax.set(xlabel='Original rows ordered by synthetic truth',ylabel='Original rows ordered by synthetic truth');
 for k in [39.5,79.5]:ax.axhline(k,color='white',lw=.6);ax.axvline(k,color='white',lw=.6)
 put(33,n,'Refitted bootstrap: '+('coassociation' if kind=='consensus' else 'pair support'),'G09 independent R08 reference, 80 attempted draws. Identical row order for both matrices; ordering uses known simulation labels only.',fig,C.iloc[order,order].rename_axis('id').reset_index());stat(33,'G09 refit',kind+' offdiag minimum',np.nanmin(A[np.tril_indices(len(A),-1)]));stat(33,'G09 refit',kind+' offdiag maximum',np.nanmax(A[np.tril_indices(len(A),-1)]));checks['symmetric '+kind]=bool(np.allclose(A,A.T,equal_nan=True))
# 34 + 35: variable geometry and independent bootstrap
q=read('G07');names=['N_g_kg','P_g_kg','K_g_kg','Ca_g_kg','Mg_g_kg'];X=q[names].to_numpy();mu,sd,V,lam,S=pca(X);R=V*np.sqrt(lam);C=100*V**2;labels=[x.split('_')[0] for x in names];rng=np.random.default_rng(35009);N=240;draws=[];oc=[];eligible=[];grid=np.round(np.linspace(.5,.7,21),2)
for b in range(N):
 _,_,W,l,_=pca(X[rng.integers(0,len(X),len(X))]);row,col=linear_sum_assignment(-abs(V.T@W));col=col[np.argsort(row)];w=W[:,col];sg=np.sign(np.sum(V*w,axis=0));w*=np.where(sg==0,1,sg);eig=l[col];sim=abs(np.sum(V*w,axis=0));gap=lambda a:np.array([min([abs(a[j]-a[k])/max(a[j],a[k]) for k in range(len(a)) if k!=j]) for j in range(len(a))]);ok=(gap(lam)>=.05)&(gap(eig)>=.05)&(sim>=.70);eligible.append(ok);draws.append(100*w*w);oc.append(abs(w*np.sqrt(eig)))
A=np.array(draws);OCC=np.array(oc);E=np.array(eligible);checks['contribution sums']=bool(np.allclose(A.sum(1),100));checks['correlation formula']=bool(np.allclose(R,np.corrcoef((X-mu)/sd,S,rowvar=False)[:len(names),len(names):]));checks['bootstrap finite']=bool(np.isfinite(A).all());stat(34,'G07','attempts',N)
fig,axs=plt.subplots(1,2,figsize=(9,4));pos=np.arange(len(names));axs[0].barh(pos,V[:,0],color=colors[0]);axs[1].barh(pos,R[:,0],color=colors[1]);
for ax,title in zip(axs,['Eigenvector coefficients','Variable–PC correlations']):ax.set(yticks=pos,yticklabels=labels,xlabel=title,xlim=(-1,1));ax.axvline(0,color='black',lw=.7);ax.invert_yaxis()
put(34,1,'Signed coefficients are not correlations','G07 correlation PCA, PC1, sign chosen by largest coefficient. Correlations equal coefficients times square root of eigenvalue.',fig,pd.DataFrame(dict(variable=names,eigenvector=V[:,0],correlation=R[:,0])));stat(34,'G07','PC1 eigenvalue',lam[0]);stat(34,'G07','PC1 contribution total',C[:,0].sum())
ix=np.argsort(-C[:,0]);fig,ax=plt.subplots(figsize=(7,4.7));ax.bar(np.arange(len(ix)),C[ix,0],color=colors[0],label='Contribution');ax.axhline(100/len(ix),color='black',ls=':',label='Equal-share reference');ax.set(xticks=np.arange(len(ix)),xticklabels=np.array(labels)[ix],ylabel='Contribution (%)');ax2=ax.twinx();ax2.plot(np.arange(len(ix)),np.cumsum(C[ix,0]),marker='o',color=colors[1]);ax2.set(ylabel='Cumulative contribution (%)',ylim=(0,105));ax.legend(loc='upper left',fontsize=8);put(34,2,'Ranked contribution and cumulative share','G07 PC1. Equal-share reference is descriptive; cumulative line uses the right axis.',fig,pd.DataFrame(dict(variable=np.array(names)[ix],contribution=C[ix,0],cumulative=np.cumsum(C[ix,0]))))
fig,ax=plt.subplots(figsize=(7,4.7));H=R[:,:2]**2;ax.bar(labels,H[:,0],color=colors[0],label='PC1');ax.bar(labels,H[:,1],bottom=H[:,0],color=colors[1],label='PC2');ax.set(ylabel='Fraction of variable variance captured',ylim=(0,1));ax.legend();put(34,3,'Communality of the first two components','G07 correlation PCA; each stack is variable-specific, not a share of total PC variance.',fig,pd.DataFrame(dict(variable=names,PC1=H[:,0],PC2=H[:,1],communality=H.sum(1))));checks['communalities within one']=bool((H.sum(1)<=1+1e-12).all())
fig,axs=plt.subplots(1,2,figsize=(10,4.6));rr=[]
for j,ax in enumerate(axs):
 count=int(E[:,j].sum());lo,hi=np.quantile(A[E[:,j],:,j],[.025,.975],axis=0) if count else (np.full(len(names),np.nan),)*2;ax.scatter(C[:,j],pos,color=colors[0],marker='D');ax.hlines(pos,lo,hi,color=colors[0]);ax.set(yticks=pos,yticklabels=labels,xlabel='Contribution (%)',title=f'PC{j+1}: {count}/{N} eligible',xlim=(0,100));ax.invert_yaxis();rr.extend(dict(variable=n,component=j+1,estimate=x,lower=l,upper=h,eligible=count,attempted=N) for n,x,l,h in zip(names,C[:,j],lo,hi));stat(34,f'PC{j+1}','eligible',count)
put(34,4,'Conditional bootstrap contribution intervals','G07, 240 iid draws, independent full-spectrum assignment, sign alignment, relative gap >=.05 and similarity >=.70. Pointwise percentile intervals only; not calibrated.',fig,pd.DataFrame(rr))
q2=read('G08');vs=['clay_pct','organic_C_g_kg','pH','CEC_cmolc_kg','bulk_density_g_cm3'];M=q2[vs].corr().to_numpy();ix=leaves_list(linkage((1-abs(M))[np.triu_indices(len(vs),1)],method='complete'));fig,ax=plt.subplots(figsize=(7,5));im=ax.imshow(M[np.ix_(ix,ix)],cmap='RdBu_r',vmin=-1,vmax=1);ls=np.array(['Clay','Organic C','pH','CEC','Bulk density'])[ix];ax.set(xticks=np.arange(len(vs)),yticks=np.arange(len(vs)),xticklabels=ls,yticklabels=ls);plt.setp(ax.get_xticklabels(),rotation=25,ha='right');fig.colorbar(im,ax=ax,label='Pearson r');put(34,5,'Redundancy is not identical to importance','G08 signed correlations ordered by complete linkage on 1 − |r|; no variables excluded.',fig,pd.DataFrame(M[np.ix_(ix,ix)],index=np.array(vs)[ix],columns=np.array(vs)[ix]).rename_axis('variable').reset_index())
# 35 OC criterion plots
fig,axs=plt.subplots(1,2,figsize=(9,4.5));rr=[]
for j,ax in enumerate(axs):
 v=abs(V[:,j]);ax.scatter(v,pos,color=colors[0]);
 for c,col in zip([.5,.6,.7],colors[:3]):ax.axvline(c/np.sqrt(lam[j]),ls='--',color=col,label=f'c={c:.1f}');rr.extend(dict(variable=n,component=j+1,cutoff=c,value=x,threshold=c/np.sqrt(lam[j]),selected=x>c/np.sqrt(lam[j])) for n,x in zip(names,v))
 ax.set(yticks=pos,yticklabels=labels,xlabel='Absolute eigenvector coefficient',title=f'PC{j+1}, eigenvalue={lam[j]:.3f}');ax.invert_yaxis();ax.legend(fontsize=8)
put(35,1,'Ovalles–Collins cutoffs in coefficient units','G07 correlation PCA; strict inequality, not a test of significance.',fig,pd.DataFrame(rr));checks['OC algebra']=all(bool(x['selected'])==bool(abs(R[names.index(x['variable']),x['component']-1])>x['cutoff']) for x in rr)
fig,ax=plt.subplots(figsize=(7,4.7));c=.6;margin=abs(R[:,:2])-c;ax.scatter(margin[:,0],pos-.12,label='PC1',color=colors[0]);ax.scatter(margin[:,1],pos+.12,label='PC2',color=colors[1]);ax.axvline(0,color='black',ls='--');ax.set(yticks=pos,yticklabels=labels,xlabel='Absolute correlation minus 0.60');ax.invert_yaxis();ax.legend();put(35,2,'Selection margins show the distance from the rule','G07, correlation-scale margin. Positive means selected; equality is not selected.',fig,pd.DataFrame([dict(variable=n,component=j+1,cutoff=c,margin=margin[i,j]) for i,n in enumerate(names) for j in range(2)]))
sel=abs(R[:,:2,None])>grid;fig,axs=plt.subplots(2,1,figsize=(8,5.7),sharex=True);rr=[]
for j,ax in enumerate(axs):
 im=ax.imshow(sel[:,j,:],aspect='auto',interpolation='nearest',vmin=0,vmax=1,cmap=matplotlib.colors.ListedColormap(['#e5e5e5','#0072B2']));ax.set(yticks=pos,yticklabels=labels,title=f'PC{j+1}');rr.extend(dict(variable=n,component=j+1,cutoff=c,selected=bool(sel[i,j,k])) for i,n in enumerate(names) for k,c in enumerate(grid))
axs[-1].set(xticks=np.arange(0,len(grid),5),xticklabels=[f'{x:.2f}' for x in grid[::5]],xlabel='Cutoff c');put(35,3,'Selection sensitivity across the cutoff grid','G07 deterministic, blue=selected and gray=not selected. Grid fraction is not bootstrap stability.',fig,pd.DataFrame(rr));checks['selection monotonicity']=bool(np.all(np.diff(sel.astype(int),axis=2)<=0))
fig,axs=plt.subplots(1,2,figsize=(10,4.5));rr=[]
for j,ax in enumerate(axs):
 n=int(E[:,j].sum());freq=(OCC[E[:,j],:,j,None]>grid).mean(0)
 for i,name in enumerate(names):ax.step(grid,freq[i],where='post',color=colors[i],label=labels[i]);rr.extend(dict(variable=name,component=j+1,cutoff=c,frequency=freq[i,k],selected_count=round(freq[i,k]*n),eligible=n,attempted=N) for k,c in enumerate(grid));
 ax.set(xlabel='Cutoff c',ylabel='Conditional selection frequency',ylim=(-.03,1.03),title=f'PC{j+1}: {n}/{N} eligible');ax.legend(fontsize=8)
put(35,4,'Bootstrap selection trajectories','G07 independent reference; same eligible draws within each component for all cutoffs. Frequencies are not posterior probabilities.',fig,pd.DataFrame(rr));checks['frequency monotonicity']=all(np.all(np.diff((OCC[E[:,j],:,j,None]>grid).mean(0),axis=1)<=1e-12) for j in range(2))
fig,ax=plt.subplots(figsize=(7,4.7));c=.6;rr=[]
for j in range(2):
 n=int(E[:,j].sum());lo,hi=np.quantile(OCC[E[:,j],:,j]-c,[.025,.975],axis=0);p=pos+(j-.5)*.24;ax.scatter(margin[:,j],p,color=colors[j],label=f'PC{j+1} ({n}/{N})');ax.hlines(p,lo,hi,color=colors[j]);rr.extend(dict(variable=name,component=j+1,cutoff=c,margin=x,lower=l,upper=h,eligible=n,attempted=N) for name,x,l,h in zip(names,margin[:,j],lo,hi))
ax.axvline(0,color='black',ls='--');ax.set(yticks=pos,yticklabels=labels,xlabel='Absolute correlation minus cutoff');ax.invert_yaxis();ax.legend();put(35,5,'Bootstrap margins and eligibility','G07 conditional pointwise percentile margins at c=.60, eligibility counts in legend. No inferential calibration.',fig,pd.DataFrame(rr));checks['interval bounds']=all(x['lower']<=x['upper'] for x in rr)
pd.DataFrame(entries).to_csv(O/'figure_inventory.csv',index=False);pd.DataFrame(stats).to_csv(O/'numeric_reference.csv',index=False);pd.DataFrame(E,columns=[f'PC{i+1}' for i in range(E.shape[1])]).to_csv(D/'bootstrap_axis_eligibility.csv',index=False);np.savez_compressed(D/'G07_bootstrap_reference.npz',contributions=A,abs_correlations=OCC,eligible=E,grid=grid,seed=35009);checks['20 figures']=len(entries)==20;checks={k:bool(v) for k,v in checks.items()};(O/'numeric_checks.json').write_text(json.dumps(checks,indent=2));assert all(checks.values()),checks
print(len(entries),len(stats),checks)
