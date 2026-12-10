"""Independent teaching calculations, not execution of pcaLab. Python >=3.10."""
from pathlib import Path
import sys,json
import numpy as np,pandas as pd
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
from scipy.cluster.hierarchy import linkage, cut_tree, dendrogram
from scipy.spatial.distance import cdist
from scipy.optimize import linear_sum_assignment
P=Path(sys.argv[1]); out=Path(sys.argv[2]);out.mkdir(parents=True,exist_ok=True)
base=P/'inst/validation/editorial09BR01'; reg=pd.read_csv(base/'dataset_registry.csv').set_index('dataset')
D={k:pd.read_csv(base/'datasets'/r.file) for k,r in reg.iterrows()}
X={k:D[k][r.response_columns.split(';')].to_numpy(float) for k,r in reg.iterrows()}
plt.rcParams.update({'font.size':11,'axes.spines.top':False,'axes.spines.right':False,'svg.fonttype':'none','font.family':'DejaVu Sans','figure.dpi':110})
manifest=[]; nums={}
def pca(x,standard=True):
    mu=x.mean(0); sd=x.std(0,ddof=1) if standard else np.ones(x.shape[1]); z=(x-mu)/sd
    u,s,vt=np.linalg.svd(z,full_matrices=False); v=vt.T
    signs=np.where(v[np.argmax(abs(v),axis=0),np.arange(v.shape[1])] <0,-1,1);v*=signs
    return z,v,s*s/(len(x)-1),z@v,mu,sd

def fig(title,xlab='',ylab=''):
    f,a=plt.subplots(figsize=(7.6,4.5));a.set(title=title,xlabel=xlab,ylabel=ylab);return f,a

def save(f,n,name,ds,desc):
    f.tight_layout(); fn=f'{n:02d}-{name}.svg'; f.savefig(out/fn,bbox_inches='tight');plt.close(f);manifest.append(dict(number=n,file=fn,dataset=ds,description=desc,provenance='Independent Python; synthetic data or explicit algebraic illustration'))
def groups(a,t,g):
    for k in sorted(set(g)): 
        m=np.asarray(g)==k;a.scatter(t[m,0],t[m,1],label=str(k),s=27,alpha=.78)
    a.legend(title='Group',fontsize=8,ncol=2);a.set_aspect('equal',adjustable='datalim')
# 1 raw plot
f,a=fig('G01: two measured traits','Height (cm)','Yield (t/ha)')
for g,df in D['G01'].groupby('trt'):a.scatter(df.height_cm,df.yield_t_ha,label=g)
a.legend(title='Treatment');save(f,1,'raw-traits','G01','Observed synthetic yield and height, stratified by treatment.')
# 2 projection, 3 Rayleigh
z,v,l,t,*_=pca(X['G01'][:,:2]);f,a=fig('Projection onto the first principal direction','Standardized yield','Standardized height');a.scatter(*z.T,s=24)
proj=t[:,[0]]@v[:,[0]].T
for q,r in zip(z,proj):a.plot([q[0],r[0]],[q[1],r[1]],color='0.6',lw=.7)
a.plot(*np.outer([-3,3],v[:,0]).T,ls='--');a.scatter(*proj.T,facecolors='none',edgecolors='tab:orange');a.set_aspect('equal');save(f,2,'projection','G01','Orthogonal projection of two standardized traits; signs fixed for illustration.')
f,a=fig('Variance along a rotating unit vector','Angle (degrees)','Sample variance');theta=np.linspace(0,np.pi,361);w=np.stack([np.cos(theta),np.sin(theta)]);S=z.T@z/(len(z)-1);a.plot(np.rad2deg(theta),np.einsum('ij,ij->j',w,S@w));a.axhline(l[0],ls='--',color='0.4',label='Largest eigenvalue');a.legend();save(f,3,'rayleigh','G01','Rayleigh quotient across a grid of directions.')
# G07 spectrum + recon
z,v,l,t,*_=pca(X['G07']);nums['G07_eigenvalues']=l.tolist();nums['G07_variance_pct']=(100*l/l.sum()).tolist();nums['G07_loadings']=v.tolist();nums['G07_corr']=(v*np.sqrt(l)).tolist()
f,a=fig('G07: correlation PCA spectrum','Component','Eigenvalue');a.plot(np.arange(1,len(l)+1),l,'o-');a.axhline(1,color='0.4',ls='--');save(f,4,'scree','G07','Full eigenvalue spectrum; one is a descriptive reference.')
f,a=fig('Rank and reconstruction error','Retained rank','Squared error / total squared norm');a.plot(range(len(l)+1),np.r_[1,1-np.cumsum(l)/l.sum()],'o-');save(f,5,'reconstruction','G07','Relative squared Frobenius error in standardized training coordinates.')
# scale invariance
x=X['G01'];x2=x.copy();x2[:,0]*=1000
f,a=fig('Changing yield units: fraction of variance in PC1','Geometry','PC1 variance (%)');labels=['Covariance\noriginal','Covariance\nconverted','Correlation\noriginal','Correlation\nconverted'];vals=[100*pca(y,s)[2][0]/pca(y,s)[2].sum() for s in [False,True] for y in [x,x2]];a.bar(labels,vals);a.set_ylim(0,105);save(f,6,'scaling','G01','A positive unit conversion changes covariance PCA but not standardized PCA.')
f,a=fig('G08: correlations among soil variables');c=np.corrcoef(X['G08'],rowvar=False);im=a.imshow(c,vmin=-1,vmax=1,cmap='RdBu_r');names=['Clay','Organic C','pH','CEC','Bulk density'];a.set_xticks(range(5),names,rotation=25,ha='right');a.set_yticks(range(5),names);f.colorbar(im,ax=a,label='Pearson r');save(f,7,'soil-correlation','G08','Marginal correlations, not causal relations.')
# diagnostics
z,v,l,t,*_=pca(X['G10']);sd=np.sqrt(np.sum(t[:,:2]**2/l[:2],axis=1));od=np.linalg.norm(z-t[:,:2]@v[:,:2].T,axis=1);f,a=fig('G10: score and orthogonal distances','Score distance (2 PCs)','Orthogonal distance');a.scatter(sd,od);i=np.argmax(np.linalg.norm(z,axis=1));a.annotate(str(D['G10'].observation_id.iloc[i]),(sd[i],od[i]),xytext=(5,5),textcoords='offset points');save(f,8,'diagnostics','G10','Distances from standardized classical fit; no deletion rule.')
z,v,l,t,*_=pca(X['G12']);f,a=fig('G12: high-dimensional spectrum','Component index','Eigenvalue');a.plot(range(1,len(l)+1),l,'o-',ms=3);a.axvline(31,ls='--',color='0.5');save(f,9,'high-dimensional','G12','32 rows, 80 columns, centered rank at most 31.')
# design incidence
f,axs=plt.subplots(1,2,figsize=(7.8,4.1),sharey=True);trs=sorted(D['G02'].trt.unique());bs=sorted(D['G02'].block.unique());
for ax,k in zip(axs,['G02','G03']):
    c=pd.crosstab(D[k].block,D[k].trt).reindex(index=bs,columns=trs,fill_value=0);ax.imshow(c,vmin=0,vmax=1,cmap='Blues');ax.set_xticks(range(len(trs)),trs);ax.set_yticks(range(len(bs)),bs);ax.set(title=k,xlabel='Treatment',ylabel='Block');
    for i in range(len(bs)):
        for j in range(len(trs)):ax.text(j,i,str(c.iloc[i,j]),ha='center',va='center',color='white' if c.iloc[i,j] else 'black')
save(f,10,'incidence','G02/G03','Treatment-by-block incidence; zero means absent plot.')
# experimental geometries
x=X['G02'];g=D['G02'].trt;z,v,l,t,mu,sc=pca(x);f,a=fig('G02: individual active scores','PC1','PC2');groups(a,t,g);save(f,11,'individual-scores','G02','Individual standardized PCA; treatments are supplementary labels.')
means=pd.DataFrame(x).groupby(g).mean().reindex(trs).to_numpy();z,v,l,t,mu,sc=pca(means);sup=((x-mu)/sc)@v;nums['G02_mean_eigenvalues']=l.tolist();f,a=fig('G02: mean-trained PCA with projected repetitions','PC1','PC2');groups(a,sup,g);a.scatter(t[:,0],t[:,1],marker='D',s=75,facecolors='none',edgecolors='black',label='Active means');
for i,k in enumerate(trs):a.annotate(k,t[i,:2],xytext=(3,6),textcoords='offset points');a.legend(fontsize=8,ncol=2)
save(f,12,'means-projection','G02','Mean-trained preprocessing and directions, applied unchanged to repetitions.')
d=D['G03'];x=X['G03'];raw=pd.DataFrame(x).groupby(d.trt).mean().reindex(trs).to_numpy();M=np.column_stack([np.ones(len(d)),pd.get_dummies(d.trt).reindex(columns=trs).iloc[:,1:].astype(float),pd.get_dummies(d.block).reindex(columns=bs).iloc[:,1:].astype(float)]);coef=np.linalg.lstsq(M,x,rcond=None)[0];pred=[]
for j,k in enumerate(trs):
    G=np.column_stack([np.ones(len(bs)),np.tile(np.eye(len(trs))[j,1:],(len(bs),1)),np.eye(len(bs))[:,1:]]);pred.append((G@coef).mean(0))
adj=np.array(pred);nums['G03_raw_means']=raw.tolist();nums['G03_adjusted_means']=adj.tolist();nums['G03_design_rank']=int(np.linalg.matrix_rank(M));f,a=fig('G03: adjusted minus arithmetic treatment means','Response','Treatment');im=a.imshow(adj-raw,cmap='RdBu_r',vmin=-np.max(abs(adj-raw)),vmax=np.max(abs(adj-raw)));a.set_xticks(range(4),['V1','V2','V3','V4']);a.set_yticks(range(5),trs);f.colorbar(im,ax=a,label='Difference (unitless)');save(f,13,'adjustment','G03','OLS additive treatment and block model, equally weighted block predictions.')
z,v,l,t,*_=pca(X['G06']);f,a=fig('G06: repeated measurements in a common PCA basis','PC1','PC2');
for k,df in D['G06'].groupby('plot'):
    ii=df.sort_values('day').index;a.plot(t[ii,0],t[ii,1],'.-',alpha=.7,label=k)
a.set_aspect('equal',adjustable='datalim');save(f,14,'trajectories','G06','Successive observed occasions within each plot; no links between plots.')
# variables OC
z,v,l,t,*_=pca(X['G07']);names=['N','P','K','Ca','Mg'];f,a=fig('G07: PC1 variable contributions','Contribution (%)','Nutrient');a.barh(names,100*v[:,0]**2);a.axvline(20,ls='--',color='0.4');save(f,15,'contribution','G07','Percentage squared unit eigenvector coefficient; equal share is 20%.')
r=v*np.sqrt(l);f,a=fig('G07: correlation loadings in PC1-PC2','Correlation with PC1','Correlation with PC2');a.add_patch(plt.Circle((0,0),1,fill=False,ls='--',color='0.5'));a.axhline(0,lw=.6,color='0.5');a.axvline(0,lw=.6,color='0.5');
for j,name in enumerate(names):a.arrow(0,0,*r[j,:2],head_width=.03,length_includes_head=True);a.text(*(r[j,:2]*1.07),name)
a.set(xlim=(-1.17,1.17),ylim=(-1.17,1.17));a.set_aspect('equal');save(f,16,'correlations','G07','Correlation loadings are bounded by the unit circle for the displayed plane.')
f,a=fig('G07: sensitivity to the screening cutoff','Cutoff c','Selected variables');grid=np.linspace(.5,.7,201)
for h in range(3):a.step(grid,(abs(r[:,h,None])>grid).sum(0),where='post',label=f'PC{h+1}')
a.legend();save(f,17,'oc-cutoffs','G07','Strict screening, computed independently from correlation loadings; no refitting.')
# near tie
f,a=fig('Eigenvector rotation under a fixed off-diagonal perturbation','Initial eigenvalue gap','Rotation (degrees)');gap=np.linspace(.001,.5,250);a.plot(gap,np.degrees(.5*np.arctan2(.1,gap)));save(f,18,'near-tie','algebraic','Two-by-two symmetric block; perturbation 0.05, plane unchanged in an embedded block.')
pilot=pd.read_csv(P/'inst/validation/benchmark09A/reference/pilot_summary.csv');f,a=fig('09A pilot: emission and coverage','Scenario and estimand','Proportion');names2=[s.replace('_',' ')+'\n'+('PC1 contribution' if 'contribution' in m else 'PC1–2 communality') for s,m in zip(pilot.scenario,pilot.metric)];ii=np.arange(len(pilot));a.bar(ii-.18,pilot.conditional_coverage,.36,label='Conditional coverage');a.bar(ii+.18,pilot.reported_and_covered,.36,label='Emission and coverage');a.axhline(.95,color='0.4',ls='--');a.set_xticks(ii,names2,fontsize=8);a.set_ylim(0,1.1);a.legend(fontsize=9);save(f,19,'coverage','09A pilot','Independent pilot results, 120 samples per scenario; not coverage of the R package.')
# clustering
z,v,l,t,*_=pca(X['G09']);L=linkage(t[:,:2],method='ward');lab=cut_tree(L,n_clusters=3).ravel()+1;f,a=fig('G09: Ward partition in retained space','PC1','PC2');groups(a,t,lab);save(f,20,'ward-scores','G09','Independent Ward clustering on two standardized PCA scores; k=3.')
f,a=fig('G09: Ward dendrogram','Observations','Ward merge height');dendrogram(L,ax=a,no_labels=True,color_threshold=0);save(f,21,'ward-tree','G09','Hierarchy of merges, no calibrated significance of branch height.')
dist=cdist(t[:,:2],t[:,:2]);sil=[]
for i,k in enumerate(lab):
    own=np.flatnonzero(lab==k);aa=dist[i,own].sum()/(len(own)-1) if len(own)>1 else 0;bb=min(dist[i,lab==j].mean() for j in set(lab) if j!=k);sil.append((bb-aa)/max(aa,bb) if len(own)>1 and max(aa,bb)>0 else 0)
f,a=fig('G09: silhouette by assigned cluster','Silhouette coefficient','Ordered observations');pos=0
for k in sorted(set(lab)):
    s=np.sort(np.array(sil)[lab==k]);a.barh(np.arange(pos,pos+len(s)),s,height=1,label=str(k));pos+=len(s)+2
a.axvline(np.mean(sil),ls='--',color='0.4');a.set_yticks([]);a.legend(title='Cluster');nums['G09_silhouette_mean']=float(np.mean(sil));save(f,22,'silhouette','G09','Independent silhouette in the same geometry as clustering.')
# 3 projections
f,axs=plt.subplots(1,3,figsize=(9.2,3.5));
for a,(i,j) in zip(axs,[(0,1),(0,2),(1,2)]):
    for k in sorted(set(lab)):a.scatter(t[lab==k,i],t[lab==k,j],s=12,alpha=.7,label=str(k))
    a.set(xlabel=f'PC{i+1}',ylabel=f'PC{j+1}');a.set_aspect('equal',adjustable='datalim')
save(f,23,'three-projections','G09','All pairwise projections of the same three coordinates; labels from the two-axis Ward partition.')
pd.DataFrame(manifest).to_csv(out/'figure_inventory.csv',index=False);(out/'reference_values.json').write_text(json.dumps(nums,indent=2));print('figures',len(manifest));print(json.dumps(nums,indent=2))
