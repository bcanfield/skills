# Building `fields.txt` from the O*NET occupation list

Date: 2026-12-01. This records how `skills/fresh-ideas/fields.txt` was built, so the build can be repeated or audited.

## Why

Step 3 of the skill draws two fields at random. Until v4.5 the orchestrating model wrote 15 fields per run. Four runs of one request gave close to a stock list: "beekeeping" on line 1 every time, and about 36 distinct fields in 60 lines. A first shipped list (65 fields, written by one model in one pass) had no source and no selection method. This build replaces it with a list drawn from a public taxonomy by fixed rules.

## Source and licence

O*NET 31.0 Database, `occupation_data.csv` (1,016 occupations), from <https://www.onetcenter.org/database.html>. Download: <https://www.onetcenter.org/dl_files/database/db_31_0_csv/occupation_data.csv>.

This list includes information from the O*NET 31.0 Database by the U.S. Department of Labor, Employment and Training Administration (USDOL/ETA), used under the [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/) licence (<https://www.onetcenter.org/license_db.html>). O*NET® is a trademark of USDOL/ETA. The list is modified: occupations were filtered, and each kept title was rewritten as a practice name. USDOL/ETA has not approved, endorsed or tested these modifications.

## Procedure

1. **Group.** Group occupations by the first two digits of the O*NET-SOC code: 23 SOC major groups.
2. **Mechanical drops.** Drop titles containing "All Other" (77) and titles starting "First-Line Supervisors" (22). 917 remain.
3. **Fixed order.** Within each group, sort by the SHA-1 hash of the code. This order decides which titles are examined, so nobody picks favourites.
4. **Filter and name.** One fresh-context subagent per group (Claude Sonnet 5.5) worked down its group in that order and stopped at 8 kept titles or the end of the group. It followed the brief below: drop a title that manages, teaches or sells another practice, is a helper variant, or repeats a kept practice; keep it only if 12 distinct named techniques, tools, phenomena or failure modes specific to the practice can be listed; name the practice in 1–3 lowercase words.
5. **Assemble.** One line per kept title, `group<TAB>field`. A practice name already used by a later group is dropped from the earlier manager title without backfill ("loss prevention", 11-9199.08).

## Result

- 281 titles examined, 173 kept, 172 after the duplicate name: 23 groups, 4 to 8 fields each.
- Drops: 108 in all. 39 were teaching another practice. The rest were mostly the same practice as one already kept or a helper variant; a minority failed the 12-technique test.
- Every group's examined titles match the hash order, and every group stopped at its eighth keep or at the end of its list.

## Limits

- **The filter is lenient.** A model can list 12 techniques for nearly any occupation, so the test removed few titles. The exclusion rules did most of the work.
- **Naming is a judgement.** Rewriting "Statistical Assistants" as "actuarial computation" is the subagent's choice. The mapping below shows every one.
- **Paid work in one country.** O*NET covers US occupations. Hobbies, sports, crafts with no occupation code (change ringing, bonsai) and natural phenomena (tide prediction) are absent.
- **Not tested.** No run has yet compared ideas from this list with ideas from another. The proposed check: for one request, the share of field-touching clusters in `pool.md` that hold no member from the two low-probability generators.

## Refresh

Rebuild on a major O*NET release, or when a field yields no field-unique cluster in two runs.

## Subagent brief

# Task: pick up to 8 fields of practice from one occupation group

**Why.** The fields go into a list that an idea-generation tool draws from at random. An LLM is handed one field and asked to find where that field already solves an unrelated problem, then to write 12 ideas that each transfer a different technique from it. So a field is only useful if it is a concrete practice with many named techniques an LLM knows well.

**Input.** Your group's file (path given in your prompt) is tab-separated: occupation code, title, description. The order is fixed. Work through it from the top, one title at a time, and stop once you have kept 8 or reached the end. Do not reorder, skip ahead or go back to swap a kept title for a better one: the fixed order is what keeps the selection free of taste.

**For each title:**

1. **Drop it** if any of these holds:
   - It manages, supervises, teaches or sells some other practice and is not a practice with its own techniques. "Physics Teachers, Postsecondary" is physics, taught: drop. "Funeral Home Managers" is funeral directing and "Special Education Teachers" is special education: these can stay.
   - It is a helper, assistant or machine-tender variant of a craft you have already kept.
   - Its practice is the same as one you have already kept.
2. **Test it.** Write 12 distinct named techniques, tools, phenomena or failure modes specific to this practice: things a practitioner would name and an outsider would not. Generic items ("communication", "scheduling", "safety checks", "quality control") do not count, and neither do near-duplicates. If you cannot reach 12 without padding, drop it. Dropping is a normal outcome.
3. **If it passes, name the practice.** Lowercase, 1 to 3 words, naming the activity and not the job: "Glass Blowers, Molders, Benders, and Finishers" becomes "glassblowing"; "Air Traffic Controllers" becomes "air traffic control". Aim for a practice, not a whole discipline ("biology") and not a single technique. If the title bundles several practices, take the one most central to the description.

**Output.** Write the output file (path given in your prompt) with one line per title you examined, in order, tab-separated, no header:

```
<code>	<title>	keep	<practice name>	<the 12 items, separated by "; ">
<code>	<title>	drop	<reason in a few words>	
```

Then reply with one line: how many kept, how many examined, and any title where the call was close.


## Mapping

| Group | Field | O*NET-SOC code | O*NET title |
|---|---|---|---|
| management | water resource management | 11-9121.02 | Water Resource Specialists |
| management | corporate sustainability | 11-1011.03 | Chief Sustainability Officers |
| management | corporate treasury | 11-3031.01 | Treasurers and Controllers |
| management | biofuel production | 11-3051.03 | Biofuels Production Managers |
| management | marketing | 11-2021.00 | Marketing Managers |
| management | hotel operations | 11-9081.00 | Lodging Managers |
| management | brownfield remediation | 11-9199.11 | Brownfield Redevelopment Specialists and Site Managers |
| business-finance | financial planning | 13-2052.00 | Personal Financial Advisors |
| business-finance | credit analysis | 13-2041.00 | Credit Analysts |
| business-finance | compensation design | 13-1141.00 | Compensation, Benefits, and Job Analysis Specialists |
| business-finance | tax examination | 13-2081.00 | Tax Examiners and Collectors, and Revenue Agents |
| business-finance | collective bargaining | 13-1075.00 | Labor Relations Specialists |
| business-finance | business continuity | 13-1199.04 | Business Continuity Planners |
| business-finance | accounting | 13-2011.00 | Accountants and Auditors |
| business-finance | cost estimating | 13-1051.00 | Cost Estimators |
| computing-math | telecommunications engineering | 15-1241.01 | Telecommunications Engineering Specialists |
| computing-math | software testing | 15-1253.00 | Software Quality Assurance Analysts and Testers |
| computing-math | gis analysis | 15-1299.02 | Geographic Information Systems Technologists and Technicians |
| computing-math | information security | 15-1299.05 | Information Security Engineers |
| computing-math | blockchain engineering | 15-1299.07 | Blockchain Engineers |
| computing-math | software development | 15-1252.00 | Software Developers |
| computing-math | project management | 15-1299.09 | Information Technology Project Managers |
| computing-math | biostatistics | 15-2041.01 | Biostatisticians |
| engineering | environmental remediation | 17-2081.00 | Environmental Engineers |
| engineering | industrial robotics | 17-3024.01 | Robotics Technicians |
| engineering | reactor physics | 17-2161.00 | Nuclear Engineers |
| engineering | architectural design | 17-1011.00 | Architects, Except Landscape and Naval |
| engineering | mine engineering | 17-2151.00 | Mining and Geological Engineers, Including Mining Safety Engineers |
| engineering | manufacturing engineering | 17-2112.03 | Manufacturing Engineers |
| engineering | mechanical drafting | 17-3013.00 | Mechanical Drafters |
| engineering | machine design | 17-2141.00 | Mechanical Engineers |
| science | remote sensing | 19-2099.01 | Remote Sensing Scientists and Technologists |
| science | econometrics | 19-3011.00 | Economists |
| science | environmental sampling | 19-4042.00 | Environmental Science and Protection Technicians, Including Health |
| science | wildlife biology | 19-1023.00 | Zoologists and Wildlife Biologists |
| science | neuropsychological assessment | 19-3039.03 | Clinical Neuropsychologists |
| science | ethnography | 19-3041.00 | Sociologists |
| science | urban planning | 19-3051.00 | Urban and Regional Planners |
| science | protein biochemistry | 19-1021.00 | Biochemists and Biophysicists |
| social-service | health education | 21-1091.00 | Health Education Specialists |
| social-service | psychotherapy | 21-1014.00 | Mental Health Counselors |
| social-service | probation supervision | 21-1092.00 | Probation Officers and Correctional Treatment Specialists |
| social-service | family therapy | 21-1013.00 | Marriage and Family Therapists |
| social-service | addiction counseling | 21-1011.00 | Substance Abuse and Behavioral Disorder Counselors |
| social-service | pastoral ministry | 21-2011.00 | Clergy |
| social-service | career counseling | 21-1012.00 | Educational, Guidance, and Career Counselors and Advisors |
| social-service | vocational rehabilitation | 21-1015.00 | Rehabilitation Counselors |
| legal | litigation | 23-1011.00 | Lawyers |
| legal | title examination | 23-2093.00 | Title Examiners, Abstractors, and Searchers |
| legal | mediation | 23-1022.00 | Arbitrators, Mediators, and Conciliators |
| legal | adjudication | 23-1023.00 | Judges, Magistrate Judges, and Magistrates |
| education-library | adapted physical education | 25-2059.01 | Adapted Physical Education Specialists |
| education-library | museum conservation | 25-4013.00 | Museum Technicians and Conservators |
| education-library | library cataloging | 25-4031.00 | Library Technicians |
| education-library | special education | 25-2055.00 | Special Education Teachers, Kindergarten |
| education-library | early childhood education | 25-2011.00 | Preschool Teachers, Except Special Education |
| education-library | museum curation | 25-4012.00 | Curators |
| education-library | archival processing | 25-4011.00 | Archivists |
| education-library | instructional design | 25-9031.00 | Instructional Coordinators |
| arts-media | industrial design | 27-1021.00 | Commercial and Industrial Designers |
| arts-media | painting | 27-1013.00 | Fine Artists, Including Painters, Sculptors, and Illustrators |
| arts-media | camera operation | 27-4031.00 | Camera Operators, Television, Video, and Film |
| arts-media | translation | 27-3091.00 | Interpreters and Translators |
| arts-media | broadcast programming | 27-2012.03 | Media Programming Directors |
| arts-media | film directing | 27-2012.00 | Producers and Directors |
| arts-media | public relations | 27-3031.00 | Public Relations Specialists |
| arts-media | fiction writing | 27-3043.00 | Writers and Authors |
| healthcare | emergency medicine | 29-1214.00 | Emergency Medicine Physicians |
| healthcare | cytology | 29-2011.02 | Cytotechnologists |
| healthcare | nursing | 29-2061.00 | Licensed Practical and Licensed Vocational Nurses |
| healthcare | pediatrics | 29-1221.00 | Pediatricians, General |
| healthcare | anesthesiology | 29-1211.00 | Anesthesiologists |
| healthcare | clinical laboratory testing | 29-2012.00 | Medical and Clinical Laboratory Technicians |
| healthcare | medical coding | 29-2072.00 | Medical Records Specialists |
| healthcare | naturopathy | 29-1299.01 | Naturopathic Physicians |
| health-support | personal care | 31-1122.00 | Personal Care Aides |
| health-support | dental assisting | 31-9091.00 | Dental Assistants |
| health-support | psychiatric care | 31-1133.00 | Psychiatric Aides |
| health-support | phlebotomy | 31-9097.00 | Phlebotomists |
| health-support | occupational therapy | 31-2011.00 | Occupational Therapy Assistants |
| health-support | sterile processing | 31-9093.00 | Medical Equipment Preparers |
| health-support | medical assisting | 31-9092.00 | Medical Assistants |
| health-support | veterinary animal care | 31-9096.00 | Veterinary Assistants and Laboratory Animal Caretakers |
| protective | firefighting | 33-2011.00 | Firefighters |
| protective | corrections | 33-3012.00 | Correctional Officers and Jailers |
| protective | loss prevention | 33-9099.02 | Retail Loss Prevention Specialists |
| protective | security screening | 33-9093.00 | Transportation Security Screeners |
| protective | security guarding | 33-9032.00 | Security Guards |
| protective | fire investigation | 33-2021.00 | Fire Inspectors and Investigators |
| protective | parking enforcement | 33-3041.00 | Parking Enforcement Workers |
| protective | police patrol | 33-3051.00 | Police and Sheriff's Patrol Officers |
| food-service | table service | 35-3031.00 | Waiters and Waitresses |
| food-service | line cooking | 35-2014.00 | Cooks, Restaurant |
| food-service | bartending | 35-3011.00 | Bartenders |
| food-service | espresso making | 35-3023.01 | Baristas |
| food-service | warewashing | 35-9021.00 | Dishwashers |
| grounds-cleaning | pest control | 37-2021.00 | Pest Control Workers |
| grounds-cleaning | pesticide application | 37-3012.00 | Pesticide Handlers, Sprayers, and Applicators, Vegetation |
| grounds-cleaning | janitorial cleaning | 37-2011.00 | Janitors and Cleaners, Except Maids and Housekeeping Cleaners |
| grounds-cleaning | arboriculture | 37-3013.00 | Tree Trimmers and Pruners |
| grounds-cleaning | landscaping | 37-3011.00 | Landscaping and Groundskeeping Workers |
| personal-service | hairstyling | 39-5012.00 | Hairdressers, Hairstylists, and Cosmetologists |
| personal-service | casino dealing | 39-3011.00 | Gambling Dealers |
| personal-service | film projection | 39-3021.00 | Motion Picture Projectionists |
| personal-service | cremation | 39-4012.00 | Crematory Operators |
| personal-service | funeral directing | 39-4031.00 | Morticians, Undertakers, and Funeral Arrangers |
| personal-service | childcare | 39-9011.00 | Childcare Workers |
| personal-service | sports betting | 39-3012.00 | Gambling and Sports Book Writers and Runners |
| personal-service | theatrical makeup | 39-5091.00 | Makeup Artists, Theatrical and Performance |
| sales | sales engineering | 41-9031.00 | Sales Engineers |
| sales | solar assessment | 41-4011.07 | Solar Sales Representatives and Assessors |
| sales | insurance sales | 41-3021.00 | Insurance Sales Agents |
| sales | real estate sales | 41-9022.00 | Real Estate Sales Agents |
| sales | travel planning | 41-3041.00 | Travel Agents |
| sales | securities trading | 41-3031.00 | Securities, Commodities, and Financial Services Sales Agents |
| sales | advertising sales | 41-3011.00 | Advertising Sales Agents |
| sales | modeling | 41-9012.00 | Models |
| office-admin | loan processing | 43-4131.00 | Loan Interviewers and Clerks |
| office-admin | teller operations | 43-3071.00 | Tellers |
| office-admin | order entry | 43-4151.00 | Order Clerks |
| office-admin | meter reading | 43-5041.00 | Meter Readers, Utilities |
| office-admin | actuarial computation | 43-9111.00 | Statistical Assistants |
| office-admin | desktop publishing | 43-9031.00 | Desktop Publishers |
| office-admin | personnel records | 43-4161.00 | Human Resources Assistants, Except Payroll and Timekeeping |
| office-admin | mailroom operations | 43-9051.00 | Mail Clerks and Mail Machine Operators, Except Postal Service |
| farming-forestry | silviculture | 45-4011.00 | Forest and Conservation Workers |
| farming-forestry | agricultural inspection | 45-2011.00 | Agricultural Inspectors |
| farming-forestry | farm mechanization | 45-2091.00 | Agricultural Equipment Operators |
| farming-forestry | produce grading | 45-2041.00 | Graders and Sorters, Agricultural Products |
| farming-forestry | mechanized logging | 45-4022.00 | Logging Equipment Operators |
| farming-forestry | animal breeding | 45-2021.00 | Animal Breeders |
| farming-forestry | horticulture | 45-2092.00 | Farmworkers and Laborers, Crop, Nursery, and Greenhouse |
| farming-forestry | commercial fishing | 45-3031.00 | Fishing and Hunting Workers |
| construction-extraction | sheet metal fabrication | 47-2211.00 | Sheet Metal Workers |
| construction-extraction | blasting | 47-5032.00 | Explosives Workers, Ordnance Handling Experts, and Blasters |
| construction-extraction | asbestos abatement | 47-4041.00 | Hazardous Materials Removal Workers |
| construction-extraction | plumbing | 47-2152.00 | Plumbers, Pipefitters, and Steamfitters |
| construction-extraction | carpet installation | 47-2041.00 | Carpet Installers |
| construction-extraction | electrical wiring | 47-2111.00 | Electricians |
| construction-extraction | wood floor refinishing | 47-2043.00 | Floor Sanders and Finishers |
| construction-extraction | oil well drilling | 47-5011.00 | Derrick Operators, Oil and Gas |
| repair | manufactured home setting | 49-9095.00 | Manufactured Building and Mobile Home Installers |
| repair | aircraft maintenance | 49-3011.00 | Aircraft Mechanics and Service Technicians |
| repair | bicycle repair | 49-3091.00 | Bicycle Repairers |
| repair | railcar repair | 49-3043.00 | Rail Car Repairers |
| repair | vending machine repair | 49-9091.00 | Coin, Vending, and Amusement Machine Servicers and Repairers |
| repair | geothermal energy | 49-9099.01 | Geothermal Technicians |
| repair | machinery lubrication | 49-9043.00 | Maintenance Workers, Machinery |
| repair | heavy equipment repair | 49-3042.00 | Mobile Heavy Equipment Mechanics, Except Engines |
| production | decorative painting | 51-9123.00 | Painting, Coating, and Decorating Workers |
| production | coil winding | 51-2021.00 | Coil Winders, Tapers, and Finishers |
| production | prepress | 51-5111.00 | Prepress Technicians and Workers |
| production | quality inspection | 51-9061.00 | Inspectors, Testers, Sorters, Samplers, and Weighers |
| production | etching and engraving | 51-9194.00 | Etchers and Engravers |
| production | butchery | 51-3021.00 | Butchers and Meat Cutters |
| production | machining | 51-4041.00 | Machinists |
| production | wood sawing | 51-7041.00 | Sawing Machine Setters, Operators, and Tenders, Wood |
| transport | dredging | 53-7031.00 | Dredge Operators |
| transport | aircraft inspection | 53-6051.01 | Aviation Inspectors |
| transport | small boat handling | 53-5022.00 | Motorboat Operators |
| transport | railroad inspection | 53-6051.00 | Transportation Inspectors |
| transport | air traffic control | 53-2021.00 | Air Traffic Controllers |
| transport | order picking | 53-7065.00 | Stockers and Order Fillers |
| transport | marine engineering | 53-5031.00 | Ship Engineers |
| transport | seamanship | 53-5011.00 | Sailors and Marine Oilers |
| military | field artillery | 55-1014.00 | Artillery and Missile Officers |
| military | infantry tactics | 55-3016.00 | Infantry |
| military | armored warfare | 55-3013.00 | Armored Assault Vehicle Crew Members |
| military | command and control | 55-3015.00 | Command and Control Center Specialists |
| military | carrier launch and recovery | 55-3012.00 | Aircraft Launch and Recovery Specialists |
| military | airborne mission crew | 55-1011.00 | Air Crew Officers |
| military | special operations | 55-3018.00 | Special Forces |
