"""Independent scientific references, not pcaLab executions. Usage: python script.py registry_dir output_dir"""
from pathlib import Path
import sys, csv, json
import numpy as np
import pandas as pd
from scipy.spatial.distance import pdist, squareform, cdist
from scipy.cluster.hierarchy import linkage, dendrogram, fcluster
from scipy.linalg import subspace_angles, helmert
from sklearn.cluster import KMeans, DBSCAN
from sklearn.metrics import adjusted_rand_score, silhouette_samples, silhouette_score
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
from matplotlib.ticker import MaxNLocator
R=Path(sys.argv[1]); O=Path(sys.argv[2]); O.mkdir(parents=True,exist_ok=True)
reg=pd.read_csv(R/'dataset_registry.csv').set_index('dataset')
metrics=[]; figs=[]; checks={}
plt.rcParams.update({'font.size':10,'axes.spines.top':False,'axes.spines.right':False,'svg.fonttype':'none','figure.dpi':150})
def get(g):
 d=pd.read_csv(R/'datasets'/reg.loc[g,'file']);return d,d[reg.loc[g,'response_columns'].split(';')].to_numpy(float)
def std(x): return (x-x.mean(0))/x.std(0,ddof=1)
def pc(x,scale=True):
 z=std(x) if scale else x-x.mean(0); u,s,vt=np.linalg.svd(z,full_matrices=False);return z,u*s,s*s/(len(z)-1),vt.T

def m(ch,case,name,value): metrics.append((ch,case,name,float(value)))
def ck(name,condition):
 checks[name]=bool(condition)
 if not condition: raise AssertionError(name)
def fig(ch,i,title,caption,draw):
 f,ax=plt.subplots(figsize=(7.4,4.6));draw(ax);ax.set_title(title,loc='left',fontweight='bold',fontsize=12);f.text(.02,.012,'Independent reference • synthetic data or exact algebra • not R package output',fontsize=8,color='.35');f.tight_layout(rect=(0,.035,1,1));name=f'v{ch:02d}-{i:02d}.svg';f.savefig(O/name,format='svg',metadata={'Date':None});plt.close(f);figs.append((ch,i,name,title,caption))
def scatter(ax,t,g=None,xlab='PC1',ylab='PC2'):
 if g is None: ax.scatter(t[:,0],t[:,1],s=23,alpha=.75)
 else:
  for a in np.unique(g): ax.scatter(t[g==a,0],t[g==a,1],s=23,alpha=.8,label=str(a))
  ax.legend(fontsize=8,frameon=False)
 ax.set(xlabel=xlab,ylabel=ylab); ax.set_aspect('equal',adjustable='datalim')
def bars(ax,labels,y,ylab):
 ax.bar(labels,y);ax.set_ylabel(ylab);ax.tick_params(axis='x',labelrotation=15)
def line(ax,x,y,xlab,ylab): ax.plot(x,y,marker='o',ms=3);ax.set(xlabel=xlab,ylabel=ylab)
# 06: feature-space geometry, composition, temporal structure, functional metric, multilevel.
a=np.linspace(0,2*np.pi,90,endpoint=False); X=np.c_[np.cos(a),np.sin(a),.4*np.cos(2*a)]; D=squareform(pdist(X,'sqeuclidean')); H=np.eye(len(X))-1/len(X)
K=np.exp(-D/2); Kc=H@K@H; e,U=np.linalg.eigh(Kc);e=e[::-1];U=U[:,::-1];T=U[:,:2]*np.sqrt(e[:2]);ck('kernel centered',np.max(abs(Kc.sum(0)))<1e-10);m(6,'curve','feature_top2_fraction',e[:2].sum()/e.sum());m(6,'curve','kernel_min_eigenvalue',e.min())
fig(6,1,'RBF kernel coordinates','A deterministic closed curve, RBF sigma=0.5; coordinates are feature-space scores.',lambda ax: (ax.scatter(T[:,0],T[:,1],c=a,cmap='viridis',s=24),ax.set(xlabel='Kernel axis 1',ylabel='Kernel axis 2'),ax.set_aspect('equal',adjustable='datalim')))
d,x=get('G07'); C=x/x.sum(1,keepdims=True); L=np.log(C); clr=L-L.mean(1,keepdims=True); ilr=clr@helmert(C.shape[1],full=False).T; ck('CLR ILR isometry',np.max(abs(pdist(clr)-pdist(ilr)))<1e-12);m(6,'G07 illustrative closure','clr_rank',np.linalg.matrix_rank(clr));m(6,'G07 illustrative closure','max_distance_error',max(abs(pdist(clr)-pdist(ilr))))
fig(6,2,'Log-ratio distance versus closed-share distance','Constructed closure of five measured nutrients, used only to illustrate ratios; not a claim of exhaustive composition.',lambda ax:(ax.scatter(pdist(C),pdist(clr),s=8,alpha=.4),ax.set(xlabel='Euclidean distance of closed shares',ylabel='Log-ratio distance')))
d,x=get('G06'); z=std(x); M=pd.DataFrame(z).groupby(d['plot']).transform('mean').to_numpy(); W=z-M; B=M-z.mean(0); ck('within between SS',np.isclose(np.sum(z*z),np.sum(W*W)+np.sum(B*B)));m(6,'G06','within_fraction',np.sum(W*W)/np.sum(z*z));m(6,'G06','between_fraction',np.sum(B*B)/np.sum(z*z))
fig(6,3,'Within and between plot scatter','Common standardized G06 metric. Repeated observations are not independent plots.',lambda ax:bars(ax,['Within plots','Between plots'],[np.sum(W*W),np.sum(B*B)],'Sum of squares'))
ix=d['plot']==d['plot'].iloc[0]; tt=d.loc[ix,'day'].to_numpy(); A=z[ix]; fig(6,4,'One plot through time','Observed order for one synthetic plot; no cross-plot lag pairs.',lambda ax: (ax.plot(tt,A,marker='o'),ax.set(xlabel='Day',ylabel='Globally standardized response'),ax.legend(reg.loc['G06','response_columns'].split(';'),fontsize=7,frameon=False)))
grid=np.array([0.,1.,2.,4.,7.]); w=np.r_[np.diff(grid)[0]/2,(np.diff(grid)[:-1]+np.diff(grid)[1:])/2,np.diff(grid)[-1]/2]; t=np.arange(1,9); F=np.sin(t[:,None]*.3)*grid[None,:]+np.cos(t[:,None])*(grid[None,:]**.5); _,_,ef,v=pc(F*np.sqrt(w),False); phi=v/np.sqrt(w[:,None]);ck('quadrature orthonormal',np.allclose(phi.T@np.diag(w)@phi,np.eye(len(w))));m(6,'irregular_grid','quadrature_weight_sum',w.sum());fig(6,5,'Functional principal directions','Constructed curves on an irregular grid; trapezoidal metric, no pointwise standardization.',lambda ax:(ax.plot(grid,phi[:,:2],marker='o'),ax.set(xlabel='Grid coordinate',ylabel='Eigenfunction'),ax.legend(['PC1','PC2'],frameon=False)))
# 07: factorial projection, block weights, streaming scatter.
d,x=get('G04'); z=std(x); grand=z.mean(0); a=pd.DataFrame(z).groupby(d.N_level).transform('mean').to_numpy()-grand;b=pd.DataFrame(z).groupby(d.water).transform('mean').to_numpy()-grand;ab=pd.DataFrame(z).groupby([d.N_level,d.water]).transform('mean').to_numpy()-grand-a-b;r=z-grand-a-b-ab; mats=[a,b,ab,r]; ss=np.array([np.sum(y*y) for y in mats]);ck('factorial orthogonal decomposition',np.allclose(sum(mats),z-grand) and np.isclose(ss.sum(),np.sum((z-grand)**2))); 
for n,vv in zip(['N','water','interaction','residual'],ss):m(7,'G04',n+'_SS',vv)
fig(7,1,'Balanced factorial effect scatter','Orthogonal balanced fixed-factor decomposition on the same standardized scale.',lambda ax:bars(ax,['N','Water','N × water','Residual'],ss,'Sum of squares'))
_,t,_,_=pc(ab,False); fig(7,2,'Interaction-effect scores','PCA of the interaction effect matrix; repeated fitted profiles overlap.',lambda ax:scatter(ax,t,(d.N_level+' / '+d.water).to_numpy()))
d,x=get('G07'); z=std(x); parts=[z[:,:3],z[:,3:]];norms=np.array([np.linalg.norm(y) for y in parts]); zz=np.c_[parts[0]/norms[0],parts[1]/norms[1]];_,_,e,v=pc(zz,False);con=np.array([np.sum(v[:3,:2]**2,axis=0),np.sum(v[3:,:2]**2,axis=0)]);ck('block contributions sum one',np.allclose(con.sum(0),1));m(7,'G07','block1_PC1_coeff_mass',con[0,0]);m(7,'G07','block2_PC1_coeff_mass',con[1,0]);fig(7,3,'Block coefficient mass','Two illustrative nutrient blocks, each Frobenius normalized; coefficient mass is not causal influence.',lambda ax:(ax.bar(['PC1','PC2'],con[0],label='N/P/K'),ax.bar(['PC1','PC2'],con[1],bottom=con[0],label='Ca/Mg'),ax.set_ylabel('Squared coefficient sum'),ax.legend(frameon=False)))
mu=np.zeros(x.shape[1]);S=np.zeros((x.shape[1],)*2);n=0; errs=[]; nn=[]
for batch in np.array_split(x,6):
 mb=batch.mean(0); nb=len(batch); diff=mb-mu; S+=(batch-mb).T@(batch-mb)+np.outer(diff,diff)*n*nb/(n+nb);mu+=diff*nb/(n+nb);n+=nb;nn.append(n);errs.append(np.max(abs(S/(n-1)-np.cov(x[:n],rowvar=False))))
ck('stream covariance',np.allclose(S/(n-1),np.cov(x,rowvar=False)));m(7,'G07','stream_cov_max_error',errs[-1]);fig(7,4,'Streaming covariance versus batch covariance','Six batches; maximum absolute discrepancy at each prefix.',lambda ax:line(ax,nn,errs,'Rows accumulated','Maximum absolute error'))
fig(7,5,'Streaming and batch eigenvalues','Full covariance scale; eigenvalues of final accumulated scatter versus full batch.',lambda ax:(ax.plot(range(1,6),np.linalg.eigvalsh(S/(n-1))[::-1],'o-',label='Stream'),ax.plot(range(1,6),np.linalg.eigvalsh(np.cov(x,rowvar=False))[::-1],'x--',label='Batch'),ax.set(xlabel='Component',ylabel='Covariance eigenvalue'),ax.legend(frameon=False)))
# 08: alternative planes, biplot, retained distance, export pixel counts.
d,x=get('G02');z,t,e,v=pc(x); group=d.trt.to_numpy();fig(8,1,'PC1–PC2 reference plane','G02 individual standardized responses; treatment labels supplementary.',lambda ax:scatter(ax,t,group));fig(8,2,'PC1–PC3 alternative plane','Same frozen coordinate system; no refit or test.',lambda ax:scatter(ax,t[:,[0,2]],group,ylab='PC3'))
d,x=get('G07'); z,t,e,v=pc(x); r=v*np.sqrt(e); ck('correlation loadings',np.allclose(r,np.corrcoef(z.T,t.T)[:5,5:]));m(8,'G07','PC12_fraction',e[:2].sum()/e.sum());
def circ(ax):
 ax.add_patch(plt.Circle((0,0),1,fill=False,ls='--',color='.5'));ax.axhline(0,color='.8');ax.axvline(0,color='.8');
 for j,l in enumerate(reg.loc['G07','response_columns'].split(';')): ax.arrow(0,0,r[j,0],r[j,1],head_width=.035,length_includes_head=True);ax.text(r[j,0]*1.08,r[j,1]*1.08,l,fontsize=8)
 ax.set(xlim=(-1.2,1.2),ylim=(-1.2,1.2),xlabel='Correlation with PC1',ylabel='Correlation with PC2');ax.set_aspect('equal')
fig(8,3,'Correlation circle, not score-space arrows','Correlations of active nutrients with standardized PCA scores.',circ)
full=pdist(z); two=pdist(t[:,:2]); ck('projection contracts distances',np.all(two<=full+1e-12));m(8,'G07','pair_distance_mean_ratio',np.mean(two/full));fig(8,4,'Distances omitted by the displayed plane','All pairs in G07; diagonal is equality of full and displayed distances.',lambda ax:(ax.scatter(full,two,s=7,alpha=.4),ax.plot([0,full.max()],[0,full.max()],'--',color='.4'),ax.set(xlabel='Full standardized distance',ylabel='Distance in PC1–PC2')))
DPI=np.array([300,600,1200]); pix=np.rint(180/25.4*DPI)*np.rint(120/25.4*DPI)/1e6; m(8,'export','600dpi_megapixels',pix[1]);fig(8,5,'Raster size at fixed physical dimensions','Calculated from 180 × 120 mm; not a measured file size or memory use.',lambda ax:bars(ax,[str(x) for x in DPI],pix,'Megapixels'))
# 09: incomplete design, contaminated reference, high-dimensional spectrum, held-out residuals.
d,x=get('G03'); lev=sorted(d.trt.unique()); block=sorted(d.block.unique()); A=np.column_stack([np.ones(len(d))]+[(d.trt==i).astype(float) for i in lev[1:]]+[(d.block==i).astype(float) for i in block[1:]]);beta=np.linalg.lstsq(A,x,rcond=None)[0]; design=np.array([[1]+[int(t==i) for i in lev[1:]]+[1/len(block)]*(len(block)-1) for t in lev]); adj=design@beta; raw=d.groupby('trt')[reg.loc['G03','response_columns'].split(';')].mean().loc[lev].to_numpy(); ck('connected design full rank',np.linalg.matrix_rank(A)==A.shape[1]);m(9,'G03','max_abs_adjustment',abs(adj-raw).max());fig(9,1,'Observed and adjusted treatment profiles','Equal-block fixed-model predictions vs observed group means, generic response V1.',lambda ax:(ax.plot(lev,raw[:,0],'o-',label='Observed'),ax.plot(lev,adj[:,0],'s--',label='Adjusted'),ax.set_ylabel('V1 (unitless)'),ax.legend(frameon=False)))
d,x=get('G10');z,t,e,v=pc(x,False); _,_,ec,vc=pc(x[1:],False); angle=np.degrees(subspace_angles(v[:,:2],vc[:,:2]))[0];m(9,'G10','omit_first_max_angle_deg',angle);fig(9,2,'Sensitivity to the injected observation','Temporary omission only; full-data and omit-first covariance eigenvalues.',lambda ax:(ax.plot(range(1,5),e,'o-',label='All'),ax.plot(range(1,5),ec,'s--',label='Temporary omission'),ax.set(xlabel='Component',ylabel='Covariance eigenvalue'),ax.legend(frameon=False)))
d,x=get('G12');z,t,e,v=pc(x);m(9,'G12','centered_rank',np.linalg.matrix_rank(z));fig(9,3,'High-dimensional rank ceiling','G12 has 32 rows and 80 columns; pad exact unobserved spectral directions with zero.',lambda ax:line(ax,np.arange(1,81),np.r_[e,np.zeros(80-len(e))],'Component','Correlation eigenvalue'))
d,x=get('G07');train=x[:48];test=x[48:]; mu=train.mean(0);s=train.std(0,ddof=1);z,t,e,v=pc(train);a=(test-mu)/s;errs=[np.mean((a-a@v[:,:k]@v[:,:k].T)**2) for k in range(1,6)];m(9,'G07','holdout_rank2_mse',errs[1]);ck('heldout projection error monotonic',np.all(np.diff(errs)<=1e-12));fig(9,4,'Held-out row reconstruction','Training transformation frozen; all features observed at projection. Not missing-cell prediction.',lambda ax:line(ax,np.arange(1,6),errs,'Retained rank','Held-out MSE'))
fit_z,t,e,v=pc(train); resid=a-a@v[:,:2]@v[:,:2].T; fig(9,5,'Held-out residual by active variable','Rank-two frozen fit; residuals evaluated only on the held-out rows.',lambda ax:bars(ax,['N','P','K','Ca','Mg'],np.mean(resid**2,axis=0),'Mean squared residual'))
# 10: exact projection, unit conversion, rank, near tie, plot means.
X=np.array([[-2,-1],[-1,-2],[1,0],[2,3]],float);S=np.cov(X,rowvar=False); angles=np.linspace(0,np.pi,181);D=np.c_[np.cos(angles),np.sin(angles)];ray=np.einsum('ij,jk,ik->i',D,S,D);m(10,'exact','max_eigenvalue',np.linalg.eigvalsh(S)[-1]);fig(10,1,'Rayleigh quotient by projection angle','Exact four-row example; maximum approaches the leading eigenvalue.',lambda ax:line(ax,np.degrees(angles),ray,'Angle (degrees)','Projected sample variance'))
d,x=get('G01'); _,_,e,v=pc(x,False);y=x.copy();y[:,0]*=1000;_,_,e2,v2=pc(y,False);_,_,a,v=pc(x);_,_,b,w=pc(y);ck('standardized unit invariance',np.allclose(a,b));m(10,'G01','cov_PC1_fraction_original',e[0]/e.sum());m(10,'G01','cov_PC1_fraction_converted',e2[0]/e2.sum());fig(10,2,'Changing units changes covariance PCA','Yield converted from t/ha to kg/ha; correlation PCA is invariant.',lambda ax:bars(ax,['Cov original','Cov converted','Cor original','Cor converted'],[e[0]/e.sum(),e2[0]/e2.sum(),a[0]/a.sum(),b[0]/b.sum()],'PC1 variance fraction'))
z,t,e,v=pc(x); rec=[np.sum(e[k:])*(len(x)-1) for k in range(5)];fig(10,3,'Reconstruction error by rank','G01 standardized matrix; training residual squared Frobenius norm.',lambda ax:line(ax,np.arange(5),rec,'Retained rank','Residual sum of squares'))
gaps=np.geomspace(.001,1,50);rot=.5*np.arctan2(.1,gaps)*180/np.pi;m(10,'tie','rotation_gap_0.02_deg',.5*np.arctan2(.1,.02)*180/np.pi);fig(10,4,'First-axis rotation near an eigenvalue tie','Fixed off-diagonal perturbation 0.05; plane unchanged by construction.',lambda ax:(ax.semilogx(gaps,rot),ax.set(xlabel='Initial eigenvalue gap',ylabel='Axis rotation (degrees)')))
d,x=get('G02'); z,t,e,v=pc(x);g=d.trt.to_numpy();fig(10,5,'Plot scores and treatment centroids','G02; centroids computed in the same individual-fit coordinate system.',lambda ax:(scatter(ax,t,g),ax.scatter(*np.array([t[g==a,:2].mean(0) for a in np.unique(g)]).T,marker='D',s=75,facecolors='none',edgecolors='black')))
# 11: cluster geometry and score retention.
d,x=get('G09');z,t,e,v=pc(x); truth=d.truth.to_numpy();full=pdist(z); ck('complete scores preserve distances',np.allclose(full,pdist(t))); m(11,'G09','distance_max_error',abs(full-pdist(t)).max());fig(11,1,'Known synthetic groups in the PC1–PC2 plane','Truth labels displayed for validation, not used to fit PCA or clusters.',lambda ax:scatter(ax,t,truth));
L=linkage(t[:,:2],method='ward');pred=fcluster(L,3,criterion='maxclust');m(11,'G09','ward2_ARI',adjusted_rand_score(truth,pred));fig(11,2,'Ward hierarchy on the retained plane','Independent SciPy Ward linkage; tree cut at three groups.',lambda ax:(dendrogram(L,truncate_mode='lastp',p=15,ax=ax,color_threshold=0),ax.set(xlabel='Collapsed leaves',ylabel='Ward merge height')))
ari=[];sil=[]
for k in range(1,5):
 pred=KMeans(n_clusters=3,random_state=4104,n_init=20).fit_predict(t[:,:k]);ari.append(adjusted_rand_score(truth,pred));sil.append(silhouette_score(t[:,:k],pred));m(11,'G09',f'kmeans_rank{k}_ARI',ari[-1]);m(11,'G09',f'kmeans_rank{k}_silhouette',sil[-1])
fig(11,3,'Known-label recovery by retained rank','K-means with fixed K=3; ARI is an external diagnostic only because truth is available.',lambda ax:line(ax,np.arange(1,5),ari,'Retained rank','Adjusted Rand index'))
pred=KMeans(n_clusters=3,random_state=4104,n_init=20).fit_predict(t[:,:2]);s=silhouette_samples(t[:,:2],pred);fig(11,4,'Silhouette distribution for the two-axis solution','Individual silhouette values, not just the mean.',lambda ax:(ax.hist(s,bins=15),ax.axvline(s.mean(),ls='--',color='.3'),ax.set(xlabel='Silhouette',ylabel='Count')))
cover=[]; nc=[];eps=np.linspace(.15,1.5,10)
for h in eps:
 pr=DBSCAN(eps=h,min_samples=5).fit_predict(t[:,:2]);cover.append(np.mean(pr>=0));nc.append(len(set(pr)-{-1}))
m(11,'G09','dbscan_eps_min_coverage',cover[0]);m(11,'G09','dbscan_eps_max_coverage',cover[-1]);fig(11,5,'Density clustering coverage across radius','Independent DBSCAN; minimum neighborhood size five; radius in the two-axis score metric.',lambda ax:line(ax,eps,cover,'Neighborhood radius','Fraction assigned to clusters'))
with (O/'numeric_reference.csv').open('w',newline='') as f: w=csv.writer(f);w.writerow(['chapter','case','metric','value']);w.writerows(metrics)
with (O/'figure_inventory.csv').open('w',newline='') as f:w=csv.writer(f);w.writerow(['chapter','figure','file','title','caption']);w.writerows(figs)
(O/'numeric_checks.json').write_text(json.dumps(checks,indent=2));print(f'{len(figs)} figures; {len(metrics)} metrics; {len(checks)} numerical checks')
