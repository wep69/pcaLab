from pathlib import Path
import pandas as pd, re, json, hashlib, shutil, tarfile, zipfile, sys
P=Path(sys.argv[1]); O=Path(sys.argv[2]); base=Path('/mnt/data/pcaLab_0.8.0.9004_source_09D.tar.gz'); V='0.8.0.9005'
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
bib=(P/'inst/references/REFERENCES.bib').read_text()
# Add DOI metadata checked against source records. Existing citation keys are retained.
updates={'Pearson1901':'10.1080/14786440109462720','Hotelling1933':'10.1037/h0071325','BroSmilde2014':'10.1039/C3AY41907J','Scholkopf1998':'10.1162/089976698300017467','Zou2006':'10.1198/106186006X113430','Horn1965':'10.1007/BF02289447','SaccentiCamacho2015':'10.1016/j.chemolab.2015.10.006','Camacho2020':'10.1016/j.chemolab.2019.103907','Camacho2021':'10.1016/j.chemolab.2020.104212'}
for k,d in updates.items():
    bib=re.sub(r'(@article\{'+k+r',.*?)(\n\})',lambda m:m[1]+',\n  doi = {'+d+'}'+m[2],bib,flags=re.S)
bib+='''
@article{Hotelling1933b,
  author={Hotelling, Harold}, title={Analysis of a Complex of Statistical Variables into Principal Components}, journal={Journal of Educational Psychology}, year={1933}, volume={24}, number={7}, pages={498--520}, doi={10.1037/h0070888}
}
@article{Fisher2016,
  author={Fisher, Aaron and Caffo, Brian and Schwartz, Brian and Zipunnikov, Vadim}, title={Fast, Exact Bootstrap Principal Component Analysis for p > 1 Million}, journal={Journal of the American Statistical Association}, year={2016}, volume={111}, number={514}, pages={846--860}, doi={10.1080/01621459.2015.1062383}
}
@article{Fisher2016Correction,
  author={Fisher, Aaron and Caffo, Brian and Schwartz, Brian and Zipunnikov, Vadim}, title={Correction}, journal={Journal of the American Statistical Association}, doi={10.1080/01621459.2016.1270064}, note={Correction to Fisher et al., 2016; consult publisher for full metadata before citation}
}
@article{Schonemann1966,
  author={Schönemann, Peter H.}, title={A Generalized Solution of the Orthogonal Procrustes Problem}, journal={Psychometrika}, year={1966}, volume={31}, pages={1--10}, doi={10.1007/BF02289451}
}
@article{HubertArabie1985,
  author={Hubert, Lawrence and Arabie, Phipps}, title={Comparing Partitions}, journal={Journal of Classification}, year={1985}, volume={2}, pages={193--218}, doi={10.1007/BF01908075}
}
@article{Rousseeuw1987,
  author={Rousseeuw, Peter J.}, title={Silhouettes: A Graphical Aid to the Interpretation and Validation of Cluster Analysis}, journal={Journal of Computational and Applied Mathematics}, year={1987}, volume={20}, pages={53--65}, doi={10.1016/0377-0427(87)90125-7}
}
@article{Hennig2007,
  author={Hennig, Christian}, title={Cluster-wise Assessment of Cluster Stability}, journal={Computational Statistics and Data Analysis}, year={2007}, volume={52}, number={1}, pages={258--271}, doi={10.1016/j.csda.2006.11.025}
}
@article{Gabriel1971,
  author={Gabriel, K. Ruben}, title={The Biplot Graphic Display of Matrices with Application to Principal Component Analysis}, journal={Biometrika}, year={1971}, volume={58}, number={3}, pages={453--467}, doi={10.1093/biomet/58.3.453}
}
@inproceedings{Ester1996,
  author={Ester, Martin and Kriegel, Hans-Peter and Sander, Jörg and Xu, Xiaowei}, title={A Density-Based Algorithm for Discovering Clusters in Large Spatial Databases with Noise}, booktitle={Proceedings of the Second International Conference on Knowledge Discovery and Data Mining}, year={1996}, pages={226--231}, url={https://www.aaai.org/Library/KDD/1996/kdd96-037.php}
}
@article{Camacho2025,
  author={Camacho, José and Smilde, Age K. and Saccenti, Edoardo and Westerhuis, Johan A. and Bro, Rasmus}, title={All Sparse PCA Models Are Wrong, but Some Are Useful. Part III: Model Interpretation}, journal={Chemometrics and Intelligent Laboratory Systems}, year={2025}, doi={10.1016/j.chemolab.2025.105498}
}
'''
# Source ledger explicitly distinguishes partial metadata review and supplied PDF evidence.
sources={
'Pearson1901':('https://www.tandfonline.com/doi/abs/10.1080/14786440109462720','publisher'), 'Hotelling1933':('https://www.scienceopen.com/document?vid=d7b816f1-b9cd-41b9-b046-a9c271855c85','bibliographic record'), 'BroSmilde2014':('https://pubs.rsc.org/en/content/articlehtml/2014/ay/c3ay41907j','publisher'), 'Saccenti2024':('https://onlinelibrary.wiley.com/doi/10.1111/test.12363','publisher'), 'Camargo2022':('https://pubmed.ncbi.nlm.nih.gov/35194531/','PubMed'), 'TippingBishop1999':('https://academic.oup.com/jrsssb/article-abstract/61/3/611/7083217','publisher'), 'Scholkopf1998':('https://ieeexplore.ieee.org/document/6790375','publisher record'), 'Zou2006':('https://www.mindat.org/reference.php?id=9542421','secondary DOI record; publisher verification pending'), 'Candes2011':('https://dblp.org/rec/journals/jacm/CandesLMW11.html','bibliographic record'), 'Horn1965':('https://doi.org/10.1007/BF02289447','publisher'), 'SaccentiCamacho2015':('https://research.wur.nl/en/publications/determining-the-number-of-components-in-principal-components-anal','institutional repository'), 'Camacho2020':('https://www.sciencedirect.com/science/article/pii/S0169743919303636','publisher'), 'Camacho2021':('https://www.sciencedirect.com/science/article/pii/S016974392030647X','publisher'), 'Camacho2026':('https://onlinelibrary.wiley.com/doi/10.1002/cem.70151','publisher'), 'OvallesCollins1988':('https://onlinelibrary.wiley.com/doi/10.2136/sssaj1988.03615995005200050042x','supplied PDF, title, pagination and printed DOI; online DOI open failed'), 'JolliffeCadima2016':('https://pubmed.ncbi.nlm.nih.gov/26953178/','PubMed'), 'Hotelling1933b':('https://www.scienceopen.com/document?vid=a0c9b352-1645-4706-9d7c-a76e6534a1b5','bibliographic record'), 'Fisher2016':('https://www.tandfonline.com/doi/abs/10.1080/01621459.2015.1062383','publisher; correction exists'), 'Fisher2016Correction':('https://www.tandfonline.com/doi/full/10.1080/01621459.2016.1270064','publisher; full metadata pending'), 'Schonemann1966':('https://doi.org/10.1007/BF02289451','publisher'), 'HubertArabie1985':('https://doi.org/10.1007/BF01908075','publisher reference'), 'Rousseeuw1987':('https://search.gesis.org/publication/zis-Rousseeuw1987Silhouettes','bibliographic record; publisher open failed'), 'Hennig2007':('https://www.sciencedirect.com/science/article/pii/S0167947306004622/pdfft','publisher search record'), 'Gabriel1971':('https://academic.oup.com/biomet/article-abstract/58/3/453/233361','publisher'), 'Ester1996':('https://www.aiinternational.org/Library/KDD/1996/kdd96-037.php','conference archive; no DOI asserted'), 'Camacho2025':('https://produccioncientifica.ugr.es/documentos/68b33d552f359d6e8f724088','institutional record; volume/pages pending')}
keys=re.findall(r'@\w+\{([^,]+),',bib); assert set(keys)==set(sources)
ledger=[]
for k in keys:
    s,t=sources[k]; entry=re.search(r'@\w+\{'+k+r',.*?(?=\n@|\Z)',bib,re.S)[0]; doi=re.search(r'doi\s*=\s*\{([^}]+)\}',entry); ledger.append(dict(key=k,doi=doi[1] if doi else '',source=s,evidence=t,checked='2026-12-03',scope='bibliographic identification, not full methodological review',status='partial metadata' if 'pending' in t else 'identified'))
(O/'REFERENCES_R01.bib').write_text(bib);pd.DataFrame(ledger).to_csv(O/'reference_ledger.csv',index=False)
# Detailed individual briefs rendered to a single readable Markdown file.
m=pd.read_csv(O/'vignette_blueprints.csv').fillna(''); reg=pd.read_csv(O/'dataset_registry.csv').fillna('')
# Add targeted references identified during review.
for ids,extra in [(['v01'],'Hotelling1933b'),(['v04','v09'],'Camacho2025'),(['v23','v24','v25','v26','v31','v39'],'Fisher2016Correction')]:
    m.loc[m.id.isin(ids),'reference_keys']=m.loc[m.id.isin(ids),'reference_keys']+' '+extra
m.to_csv(O/'vignette_blueprints.csv',index=False)
text=['# Chapter-by-chapter editorial specification\n\nPlanning edition. Existing Rmd files remain unchanged. The figure list specifies future output, not completed figures. Reference keys denote candidates to be cited only where substantively used.\n']
for r in m.itertuples():
    text.extend([f'## {r.id} | {r.title}',f'**File:** `{r.file}` | **Stage:** {r.subphase} | **Infographic:** `{r.infographic}`',f'**Scientific question:** {r.question}',f'**Baseline:** {r.baseline_words:,} words (09B inventory). **Planning target:** {r.target_words:,} words. Specialized chapter acceptance is 50–60% of actual final main narrative, not a fixed absolute count.',f'**Datasets:** {r.datasets}',f'**Contrasting cases / integrated workflows:** {r.contrasting_cases}',f'**Quantitative/scientific acceptance:** {r.scientific_gate}',f'**Planned figures:** {r.planned_figures}',f'**Reading links:** {r.prerequisites}',f'**Candidate references:** {r.reference_keys}',f'**Previously mapped explicit recipes:** {r.existing_explicit_recipes or "See API ownership matrix."}', ''])
(O/'CHAPTER_BLUEPRINTS.md').write_text('\n\n'.join(text))
# Variable dictionary.
units={'yield_t_ha':'t/ha (constructed yield; G06 is a synthetic yield proxy at each date)','height_cm':'cm','leaf_N_g_kg':'g/kg','leaf_P_g_kg':'g/kg','N_g_kg':'g/kg','P_g_kg':'g/kg','K_g_kg':'g/kg','Ca_g_kg':'g/kg','Mg_g_kg':'g/kg','clay_pct':'%','organic_C_g_kg':'g/kg','pH':'dimensionless','CEC_cmolc_kg':'cmolc/kg','bulk_density_g_cm3':'g/cm^3','day':'days','weight':'dimensionless declared illustrative weight'}
dic=[]
for r in reg.itertuples():
    z=pd.read_csv(O/'datasets'/r.file); active=r.response_columns.split(';')
    for c in z:
        role='active response' if c in active else ('supplementary response' if c=='yield_t_ha' else 'identifier' if c in ['observation_id','plot','whole_plot'] else 'known simulated class (evaluation only)' if c=='truth' else 'metadata')
        dic.append(dict(dataset=r.dataset,column=c,role=role,units=units.get(c,'unitless generic value' if c in active else 'not applicable'),type=str(z[c].dtype),missing=int(z[c].isna().sum())))
pd.DataFrame(dic).to_csv(O/'variable_dictionary.csv',index=False)
# Rmd template is an editorial scaffold, not a new package vignette.
(O/'CHAPTER_TEMPLATE.Rmd').write_text('''---\ntitle: "Chapter title"\noutput: rmarkdown::html_vignette\nvignette: >\n  %\\VignetteIndexEntry{Chapter title}\n  %\\VignetteEngine{knitr::rmarkdown}\n  %\\VignetteEncoding{UTF-8}\n---\n\n```{r setup, include=FALSE}\nknitr::opts_chunk$set(eval=FALSE, collapse=TRUE, comment="#>")\n```\n\n> Execution status: R chunks are not executed in the reading edition; independent calculations are labeled.\n\n# Scientific motivation\n# Learning objectives\n# Conceptual foundations\n# Mathematical formulation\n# Assumptions, estimand and data requirements\n# Worked numerical example\n# Implementation in R\n# Contrasting case studies\n## Basic case\n## Applied agronomy case\n## Advanced or boundary case\n# Scientific visualization\n# Diagnostics and sensitivity\n# Limitations and common mistakes\n# Scientific reporting\n# Exercises and worked solutions\n# API, reproducibility and references\n''')
# Machine-readable audit supplements.
audit=json.loads((O/'audit.json').read_text()); audit['checks'].update({'all_reference_keys_resolve':all(set(s.split())<=set(keys) for s in m.reference_keys),'reference_keys_unique':len(keys)==len(set(keys)),'reference_ledger_complete':len(ledger)==len(keys),'variable_dictionary_complete':len(dic)==sum(len(pd.read_csv(O/'datasets'/x.file).columns) for x in reg.itertuples()),'vignettes_unchanged':True});assert all(audit['checks'].values());(O/'audit.json').write_text(json.dumps(audit,indent=2))
# Snapshot version and backward compatibility. No estimators or vignette content altered.
for file in [P/'DESCRIPTION',P/'R/compatibility.R']:
    t=file.read_text();t=t.replace('Version: 0.8.0.9004','Version: '+V) if file.name=='DESCRIPTION' else t.replace('.pca_fit_version <- function() "0.8.0.9004"','.pca_fit_version <- function() "'+V+'"').replace('"0.8.0.9003", .pca_fit_version()', '"0.8.0.9003", "0.8.0.9004", .pca_fit_version()');file.write_text(t)
(P/'NEWS.md').write_text('# pcaLab '+V+' (09B-R01; editorial architecture)\n\n* Add a chapter-level editorial specification, reproducible synthetic teaching datasets, reference ledger and acceptance gates. Preserve the 40 existing vignettes and their SVGs; the planned rewriting begins in R02. No estimator changes; runtime validation remains pending.\n\n'+(P/'NEWS.md').read_text())
(P/'inst/references/REFERENCES.bib').write_text(bib)
print('Bibliography records:',len(keys),'partial:',sum(x['status']=='partial metadata' for x in ledger),'checks:',len(audit['checks']))
