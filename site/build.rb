require 'yaml'
require 'date'
require 'json'
require 'cgi'
require 'fileutils'
require 'digest'
require 'kramdown'

ROOT = File.expand_path(__dir__)
SRC = File.join(ROOT, 'source')
OUT = File.dirname(ROOT)
ORIGIN = 'https://ashutoshtrivedi.com'
LINKS = YAML.load_file(File.join(SRC, '_config.yml'))['links']
NAV = [['Home','/'],['Research','/research/'],['Publications','/publications/'],['People','/students/'],['Teaching','/teaching/'],['Talks','/talks/'],['CV','/cv/']]
$routes = []
def esc(s); CGI.escapeHTML(s.to_s); end
def versioned_asset(name)
  "/assets/#{name}?v=#{Digest::SHA256.file(File.join(ROOT, name)).hexdigest[0, 12]}"
end
def md(s)
  Kramdown::Document.new(s.to_s.gsub(/:contentReference\[.*?\]\{.*?\}/, '')).to_html
end
def page(path, title, description, body, extra = '')
  url = ORIGIN + path
  full_title = path == '/' ? 'Ashutosh Trivedi | Computer Science · CU Boulder' : "#{title} | Ashutosh Trivedi"
  person = {'@context'=>'https://schema.org','@type'=>'ProfilePage','@id'=>url+'#page','url'=>url,'name'=>full_title,'mainEntity'=>{'@type'=>'Person','@id'=>ORIGIN+'/#person','name'=>'Ashutosh Trivedi','url'=>ORIGIN+'/','image'=>ORIGIN+'/images/ashutosh-trivedi.jpg','jobTitle'=>'Associate Professor of Computer Science','affiliation'=>{'@type'=>'CollegeOrUniversity','name'=>'University of Colorado Boulder','url'=>'https://www.colorado.edu/'},'email'=>'mailto:ashutosh.trivedi@colorado.edu','sameAs'=>[LINKS['scholar'],LINKS['dblp']],'knowsAbout'=>['Formal Methods','Reinforcement Learning','Trustworthy AI','Medical and Cyber-Physical Systems']}}
  nav = NAV.map{|name,href| "<a href=\"#{href}\"#{path == href ? ' aria-current="page"' : ''}>#{esc(name)}</a>"}.join("\n")
  html = <<~HTML
  <!doctype html>
  <html lang="en">
  <head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>#{esc(full_title)}</title>
  <meta name="description" content="#{esc(description)}">
  <link rel="canonical" href="#{url}">
  <meta property="og:type" content="#{path.start_with?('/papers/') ? 'article' : 'website'}">
  <meta property="og:title" content="#{esc(full_title)}">
  <meta property="og:description" content="#{esc(description)}">
  <meta property="og:url" content="#{url}">
  <meta property="og:site_name" content="Ashutosh Trivedi">
  <script src="#{versioned_asset('theme.js')}"></script>
  <link rel="stylesheet" href="#{versioned_asset('site.css')}">
  <script type="application/ld+json">#{JSON.generate(person).gsub('<','\\u003c')}</script>
  #{extra}
  </head>
  <body>
  <a class="skip-link" href="#main">Skip to content</a>
  <header><nav aria-label="Main navigation">#{nav}</nav><button class="theme-toggle" type="button" aria-label="Dark mode" aria-pressed="false" title="Switch to dark mode" hidden><svg viewBox="0 0 24 24" width="18" height="18" aria-hidden="true"><circle cx="12" cy="12" r="8" fill="none" stroke="currentColor" stroke-width="1.4"/><path d="M12 4a8 8 0 0 0 0 16Z" fill="currentColor"/></svg></button></header>
  <main id="main">#{body}</main>
  <footer><p>Ashutosh Trivedi · University of Colorado Boulder<br><a href="mailto:ashutosh.trivedi@colorado.edu">ashutosh.trivedi@colorado.edu</a></p></footer>
  </body>
  </html>
  HTML
  file = path.end_with?('/') ? File.join(OUT,path,'index.html') : File.join(OUT,path)
  FileUtils.mkdir_p(File.dirname(file))
  File.write(file,html)
  $routes << path
end

FileUtils.mkdir_p(File.join(OUT,'assets/img'))
FileUtils.cp_r(File.join(SRC,'assets/img/research'), File.join(OUT,'assets/img'))
FileUtils.cp_r(File.join(SRC,'assets/img/group'), File.join(OUT,'assets/img'))
FileUtils.cp(File.join(ROOT,'publications.mjs'), File.join(OUT,'assets/publications.mjs'))
FileUtils.cp(File.join(ROOT, 'site.css'), File.join(OUT, 'assets/site.css'))
%w[genealogy.css genealogy.mjs theme.js].each { |f| FileUtils.cp(File.join(ROOT, f), File.join(OUT, 'assets', f)) }
# Rebuild the cached genealogy offline. Network refresh is a separate explicit command.
abort 'Genealogy rendering failed' unless system('python3', File.join(ROOT, 'genealogy-render.py'))
FileUtils.mkdir_p(File.join(OUT, 'images'))
FileUtils.cp(File.join(SRC,'assets/img/ashutosh.jpeg'), File.join(OUT,'images/ashutosh-trivedi.jpg'))
FileUtils.cp(File.join(SRC,'assets/AshutoshTrivedi_CV.pdf'), File.join(OUT,'assets/AshutoshTrivedi_CV.pdf'))
FileUtils.cp_r(File.join(SRC,'assets/papers'),File.join(OUT,'assets'))
FileUtils.cp_r(File.join(SRC,'assets/talks'),File.join(OUT,'assets'))

PAPERS = Dir[File.join(SRC,'_papers/*.md')].map do |f|
  p = YAML.load(File.read(f).split(/^---\s*$\n?/)[1]); p['slug'] = File.basename(f,'.md'); p
end.sort_by{|p| [-p['year'],p['title']]}
# Repair the empty supplied citation using only the supplied bibliographic fields.
PAPERS.each do |p|
  bib=File.join(OUT,'assets/papers',p['slug']+'.bib')
  if !File.exist?(bib) || File.zero?(bib)
    File.write(bib,"@inproceedings{#{p['slug']},\n  title = {#{p['title']}},\n  author = {#{p['authors'].join(' and ')}},\n  booktitle = {#{p['venue'].gsub(/[{}]/,'')}},\n  year = {#{p['year']}}\n}\n")
  end
end
def resources(p)
  %w[pdf html arxiv doi code bibtex slides video dblp].map do |key|
    href = p[key].to_s.strip
    next if href.empty?
    href = '/'+href unless href.start_with?('/','https://','http://')
    href = href.sub('/22025-neus','/2025-neus')
    next if href.start_with?('/') && (!File.file?(OUT+href) || File.zero?(OUT+href))
    label = {'pdf'=>'Paper (PDF)','html'=>'Paper (HTML)','arxiv'=>(href.include?('arxiv.org') ? 'arXiv' : 'Proceedings'),'doi'=>'Publisher','code'=>'Code','bibtex'=>'BibTeX','slides'=>'Slides','video'=>'Video','dblp'=>'DBLP'}[key]
    "<a href=\"#{esc(href)}\">#{label}</a>"
  end.compact.join(' <span aria-hidden="true">·</span> ')
end
def venue(p)
  v=p['venue'].gsub(/[{}]/,'').strip
  return 'Findings of ACL, 2025' if p['slug'].include?('2025-acl')
  return 'ICSE, 2025' if p['slug'].include?('2025-icse')
  return 'IJCAI, 2025' if p['slug'].include?('2025-ijcai')
  v.include?(p['year'].to_s) ? v : "#{v}, #{p['year']}"
end
TOPICS = {
  'rl' => ['Reinforcement learning', /reinforcement|reward machine|decision process|discount|time preference/i],
  'control' => ['Verification and control', /certificate|control|dynamical|pacemaker|cardiac|cyber.physical|hybrid|timed|simulation relation|neural network verification/i],
  'accountability' => ['AI accountability', /fairness|fair ml|discriminat|accountab|tax prep|tax-prep|legal|metamorphic/i],
  'reasoning' => ['Languages and reasoning', /language|automata|automaton|llm|reasoning|explain|puzzle|hitori|sudoku|text.to.sql|kv.cache/i],
  'games' => ['Games and theoretical foundations', /game|bisimulat|reachability|logic|pushdown|recursive|recursion|parity/i]
}
def publication_topics(p)
  TOPICS.map { |key, (_, pattern)| key if p['title'].match?(pattern) }.compact
end

def entry(p)
  title_url = "/papers/#{p['slug']}/"
  "<li class=\"publication\" id=\"#{p['slug']}\" data-topics=\"#{publication_topics(p).join(' ')}\"><article><h3><a href=\"#{esc(title_url)}\">#{esc(p['title'])}</a></h3><p>#{p['authors'].map{|a| a == 'Ashutosh Trivedi' ? '<strong>Ashutosh Trivedi</strong>' : esc(a)}.join(', ')}.</p><p><em>#{esc(venue(p))}</em>#{p['award'] ? '<br><span class="award">'+esc(p['award'])+'</span>' : ''}</p><p class=\"resources\">#{resources(p)}</p></article></li>"
end
NEWS = YAML.load_file(File.join(SRC,'_data/news.yml')).reject { |item| item['draft'] }
def news_rows(items, compact: false)
  '<ul class="news">'+items.map{|n| '<li><time datetime="'+(n['datetime'] || Date.strptime(n['date'],'%b %Y').strftime('%Y-%m'))+'">'+esc(n['date'])+'</time><div>'+(compact ? (n['summary'] || n['text']) : n['text'])+'</div></li>'}.join+'</ul>'
end
selected = %w[2024-cav-regular-rl 2024-hscc-closure-certificates 2025-icse-fairness-evt]
def contribution(p)
  award = p['award'] ? '<span class="contribution-award">'+esc(p['award'])+'</span>' : ''
  %(<li><p class="contribution-theme">#{esc(p['research_question'])}</p><h3><a href="/papers/#{p['slug']}/">#{esc(p['title'])}</a></h3><p>#{esc(p['plain_summary'])}</p><p class="contribution-venue">#{esc(venue(p))}#{award}</p><p class="resources">#{resources(p)}</p></li>)
end
home = <<~HTML
<section class="intro" aria-labelledby="name">
<img src="/images/ashutosh-trivedi.jpg?v=#{Digest::SHA256.file(File.join(SRC, 'assets/img/ashutosh.jpeg')).hexdigest[0, 12]}" width="280" height="280" alt="Portrait of Ashutosh Trivedi" fetchpriority="high">
<div><h1 id="name">Ashutosh Trivedi</h1><p class="affiliation">Associate Professor of Computer Science<br>University of Colorado Boulder</p>
<p class="research-lead">I develop formal methods for learning and decision-making under uncertainty. My goal is to build AI agents whose decisions we can verify against explicit safety, fairness, and regulatory requirements.</p>
<p>My research draws on reinforcement learning, automata theory, and stochastic games. I am particularly interested in combining the reasoning capabilities of language models with automated theorem proving, and in establishing which guarantees autonomous systems retain as they adapt to new conditions.</p>
<p class="profile-links intro-actions"><a href="/research/">Research</a> · <a href="#collaborations">Collaborations</a> · <a href="/students/#join-the-group">Prospective students</a></p>
<p class="profile-links"><a href="/cv/">CV</a> · <a href="#{LINKS['scholar']}">Google Scholar</a> · <a href="#{LINKS['github']}" aria-label="GitHub — CUPLV research group">GitHub</a> · <a href="https://www.colorado.edu/cs/">CU Boulder</a> · <a href="/genealogy/">Academic genealogy</a> · <a href="mailto:ashutosh.trivedi@colorado.edu">Email</a></p></div>
</section>
<section aria-labelledby="collaborations">
<h2 id="collaborations">Research Directions and Collaborations</h2>
<p>I welcome collaborations with researchers, engineers, and policy experts in industry and government. Here are three problems I’d like to pursue together.</p>
<ul>
<li><strong>Verifiable AI agents.</strong> How can we enforce limits on an agent’s authority when it plans and acts over many steps? I want to develop methods that check a proposed action against both the rules governing the task and the agent’s prior decisions.</li>
<li><strong>Neurosymbolic reasoning.</strong> Can a language model explain a decision in terms that a domain expert can review and a proof checker can verify? One application is determining whether an eligibility decision follows from the relevant regulations and the facts of a case.</li>
<li><strong>Assurance of autonomous systems.</strong> Which safety guarantees carry over when a controller trained in simulation operates in the physical world? I’m interested in using cardiac digital twins to study how differences between patients affect the safety of adaptive pacing strategies.</li>
</ul>
<p>If you’re working on a related problem, <a href="mailto:ashutosh.trivedi@colorado.edu">email me</a> with a brief description of the system and the behavior you need to verify.</p>
</section>
<section aria-labelledby="news"><h2 id="news">Recent News</h2>#{news_rows(NEWS.select { |item| item['featured'] }.first(4), compact: true)}<p class="more"><a href="/news/">All news</a></p></section>
<section aria-labelledby="selected"><h2 id="selected">Selected Contributions</h2><ol class="home-contributions" role="list">#{selected.map{|slug| contribution(PAPERS.find{|p| p['slug']==slug})}.join}</ol><p class="more"><a href="/research/#selected-contributions">More research contributions</a> · <a href="/publications/">All publications</a></p></section>
<section aria-labelledby="students"><h2 id="students">Students and Group</h2><p>I work with students and postdoctoral researchers in the <a href="https://plv.colorado.edu/">Programming Languages and Verification (CUPLV)</a> group.</p><p><a href="/students/">People</a> · <a href="/students/#join-the-group">Join the group</a> · <a href="/students/#group-life">Group life through the years</a></p></section>
<section aria-labelledby="teaching"><h2 id="teaching">Teaching</h2><p>I teach theoretical computer science, reinforcement learning, and cyber-physical systems.</p><p><a href="/teaching/">Courses and teaching history</a></p></section>
HTML
page('/','Home','Ashutosh Trivedi, Associate Professor of Computer Science at CU Boulder. Research in formal methods, reinforcement learning, trustworthy AI, and cyber-physical systems.',home)

def source_body(file)
  s=File.read(File.join(SRC,file)).split(/^---\s*$\n?/,3).last
  s.gsub!(/<h1>.*?<\/h1>/m,'')
  LINKS.each{|k,v| s.gsub!("{{ site.links.#{k} }}",v)}
  s.gsub!(%r{(?<=["(])/group/},'/students/')
  md(s)
end

# Research-page references use the same records and venue formatter as publications.
def research_paper(slug)
  PAPERS.find { |paper| paper['slug'] == slug } or raise "Unknown paper: #{slug}"
end

def research_link(slug, label = nil)
  paper = research_paper(slug)
  "<a href=\"/papers/#{paper['slug']}/\">#{esc(label || paper['title'])}</a>"
end

def research_venue(slug)
  paper = research_paper(slug)
  ["<span class=\"research-venue\">#{esc(venue(paper))}</span>", paper['award'] && esc(paper['award'])].compact.join(' · ')
end

def representative_work(slugs)
  '<p class="representative-label"><strong>Representative work:</strong></p><ul class="representative-work" role="list">' +
    slugs.map { |slug| "<li>#{research_link(slug)} <span class=\"research-citation\">— #{research_venue(slug)}</span></li>" }.join + '</ul>'
end

research = <<~HTML
<div class="research-page">
<h1>Research</h1>
<p class="research-vision"><strong>I study how formal specifications can guide the design of learning algorithms and the verification of autonomous systems.</strong></p>
<p>My current interests include verifying the actions of AI agents over extended interactions, combining language models with symbolic reasoning, and establishing safety guarantees for adaptive controllers.</p>
<p class="research-summary"><a href="#formal-foundations">Reinforcement learning</a> · <a href="#verified-learning-control">Control</a> · <a href="#auditable-ai-software">Software testing and explanation</a></p>

<section class="research-program" aria-labelledby="formal-foundations">
<span id="formal-methods" aria-hidden="true"></span><span id="reinforcement-learning" aria-hidden="true"></span>
<h2 id="formal-foundations">Reinforcement Learning and Stochastic Games</h2>
<figure class="research-figure"><a href="/assets/img/research/regular-rl-tangram.png"><img src="/assets/img/research/regular-rl-tangram.png" width="976" height="450" alt="Six colored tiles around a gray X-shaped target, alongside their arrangement covering the target." loading="lazy" decoding="async"></a><figcaption>Modified tangram from <em>Regular Reinforcement Learning</em>. <a href="/assets/papers/2024-cav-regular-rl.pdf#page=18">Fig. 11 (PDF)</a></figcaption></figure>
<p>I study reinforcement learning with temporal objectives, recursive decision processes, and stochastic games in which players value future outcomes differently. My collaborators and I have developed automata-based methods for learning policies that maximize the probability of satisfying a temporal specification.</p>
<ul class="research-directions">
<li>Reinforcement learning with temporal and omega-regular objectives</li>
<li>Regular languages, automata, and reward machines</li>
<li>Recursive and branching decision processes</li>
<li>Continuous-time and physically grounded reinforcement learning</li>
<li>History-dependent and nonstandard discounting models</li>
</ul>
#{representative_work(%w[2024-cav-regular-rl 2022-neurips-rrl 2019-tacas-omega-rl 2025-ijcai-continuous-time-rewards])}
</section>

<section class="research-program" aria-labelledby="verified-learning-control">
<span id="medical-and-cyber-physical-systems" aria-hidden="true"></span>
<h2 id="verified-learning-control">Verification for Learning and Control</h2>
<figure class="research-figure"><a href="/assets/img/research/vehicle-trajectories.png"><img src="/assets/img/research/vehicle-trajectories.png" width="528" height="536" alt="Source and target vehicle trajectories through the same obstacle course." loading="lazy" decoding="async"></a><figcaption>Controller transfer from a three-dimensional to a five-dimensional vehicle model. <a href="/assets/papers/2025-neus-stochastic-neural-simulation.pdf#page=10">Fig. 2b (PDF)</a></figcaption></figure>
<p>I develop methods for verifying long-term properties of dynamical systems and transferring correctness guarantees between controllers. A central challenge is to characterize how much a physical system can differ from its model while preserving a safety guarantee.</p>
<ul class="research-directions">
<li>Barrier, Lyapunov, and closure certificates</li>
<li>Formal abstractions and simulation relations</li>
<li>Safe transfer between learned controllers</li>
<li>Runtime monitoring and shielding for reinforcement learning</li>
<li>Safety-critical applications, including medical devices and cardiac control</li>
</ul>
<p>In cardiac pacing, I am interested in using digital twins to evaluate how well learned control policies generalize across patients.</p>
#{representative_work(%w[2025-neus-stochastic-neural-simulation 2024-hscc-closure-certificates])}
</section>

<section class="research-program" aria-labelledby="auditable-ai-software">
<span id="trustworthy-ai" aria-hidden="true"></span>
<h2 id="auditable-ai-software">Software Testing, Fairness, and Explanation</h2>
<figure class="research-figure"><a href="/assets/img/research/hitori-stages.png"><img src="/assets/img/research/hitori-stages.png" width="676" height="552" alt="Four Hitori grids highlighting deductions and a connectivity constraint." loading="lazy" decoding="async"></a><figcaption>Stages of a Hitori proof combining logical deductions and visual explanations. <a href="/assets/papers/2025-arxiv-hitori.pdf#page=2">Fig. 2 (PDF)</a></figcaption></figure>
<p>I study how to translate legal requirements into tests for automated decision systems. In collaboration with tax and legal experts, we identified missing eligibility checks in tax preparation software. My current interests include auditing the effects of policy changes on individual decisions.</p>
<p>My work on neurosymbolic reasoning combines language models and automated deduction to explain sequences of decisions. I am interested in producing explanations that domain experts can review and formal tools can independently verify.</p>
<ul class="research-directions">
<li>Fairness testing and discrimination discovery</li>
<li>Metamorphic and relational testing</li>
<li>Neurosymbolic reasoning and proof-guided explanation</li>
<li>Regulatory and legal accountability</li>
<li>Explanation of sequential and combinatorial reasoning</li>
</ul>
#{representative_work(%w[2025-icse-fairness-evt 2025-ase-discrimination-clusters 2023-icse-seis-tax-prep 2025-arxiv-hitori 2025-acl-explaining-puzzles])}
</section>

<section class="research-contributions" aria-labelledby="selected-contributions">
<h2 id="selected-contributions">Selected Contributions</h2>
<ol class="contribution-list" role="list">
<li><h3>#{research_link('2024-cav-regular-rl')}</h3>
<p>We use regular languages to describe sets of states and rational transductions to describe how actions transform those sets.</p>
<p class="research-citation">#{research_venue('2024-cav-regular-rl')}</p></li>
<li><h3>#{research_link('2022-neurips-rrl')}</h3>
<p>We developed Recursive Q-learning and established convergence guarantees for several classes of recursive Markov decision processes.</p>
<p class="research-citation">#{research_venue('2022-neurips-rrl')}</p></li>
<li><h3>#{research_link('2024-hscc-closure-certificates', 'Certificates for Learning-Enabled Control')}</h3>
<p>We developed closure certificates for verifying temporal properties and simulation relations for transferring guarantees between stochastic systems.</p>
<p class="research-citation">#{research_link('2024-hscc-closure-certificates')} (#{esc(venue(research_paper('2024-hscc-closure-certificates')))}) · #{research_link('2025-neus-stochastic-neural-simulation')} (#{esc(venue(research_paper('2025-neus-stochastic-neural-simulation')))})</p></li>
<li><h3>#{research_link('2023-icse-seis-tax-prep', 'Testing Tax Software and Machine Learning Models')}</h3>
<p>We compare related tax returns to catch errors in eligibility rules and use extreme value theory to estimate how badly a model can disadvantage an individual.</p>
<p class="research-citation">#{research_link('2023-icse-seis-tax-prep', 'Tax preparation software')} (#{esc(venue(research_paper('2023-icse-seis-tax-prep')))}) · #{research_link('2025-icse-fairness-evt')} (#{esc(venue(research_paper('2025-icse-fairness-evt')))})</p></li>
</ol>
</section>
<p class="research-all"><a href="/publications/">View all publications <span aria-hidden="true">→</span></a></p>
</div>
HTML
page('/research/','Research','Ashutosh Trivedi’s research on reinforcement learning, stochastic games, control, fairness, and software testing.',research)
all_publications = (PAPERS + JSON.parse(File.read(File.join(SRC, '_data/dblp-publications.json')))).sort_by { |p| [-p['year'], p['title']] }
years=all_publications.map{|p|p['year']}.uniq
pubs='<h1>Publications</h1><p>Browse papers and preprints by topic, title, or author. See also <a href="'+LINKS['scholar']+'">Google Scholar</a>, <a href="'+LINKS['dblp']+'">DBLP</a>, and my <a href="/cv/">CV</a>.</p>'
pubs+='<form id="publication-filters" class="publication-filters" role="search" hidden><div><label for="paper-search">Search publications</label><input id="paper-search" type="search" placeholder="Title, author, or keyword" autocomplete="off"></div><div><label for="paper-topic">Topic</label><select id="paper-topic"><option value="">All topics</option>'+TOPICS.map{|key,(label,_)| '<option value="'+key+'">'+label+'</option>'}.join+'</select></div><button type="reset">Clear filters</button><p id="publication-count" role="status" aria-live="polite" aria-atomic="true"></p></form><p id="publication-empty" hidden>No publications match these filters. Try another term or clear the filters.</p>'
pubs+='<nav class="year-nav" aria-label="Publication years">'+years.map{|y|"<a href=\"#year-#{y}\">#{y}</a>"}.join+'</nav>'
years.each{|y|pubs+="<section class=\"publication-year\" aria-labelledby=\"year-#{y}\"><h2 id=\"year-#{y}\">#{y}</h2><ol class=\"publications\">"+all_publications.select{|p|p['year']==y}.map{|p|entry(p)}.join+'</ol></section>'}
page('/publications/','Publications','Publications by Ashutosh Trivedi and collaborators, with authors, venues, paper PDFs, arXiv, and BibTeX citations.',pubs, '<script type="module" src="/assets/publications.mjs"></script>')
all_publications.each do |p|
  pdf_url = p['pdf'].to_s.strip
  pdf_url = ORIGIN + '/' + pdf_url.sub(/^\//,'') unless pdf_url.empty? || pdf_url.start_with?('https://','http://')
  extra='<meta name="citation_title" content="'+esc(p['title'])+'">'+p['authors'].map{|a|'<meta name="citation_author" content="'+esc(a)+'">'}.join+'<meta name="citation_publication_date" content="'+p['year'].to_s+'">'
  unless venue(p).match?(/preprint|arXiv/i)
    citation_venue = p['dblp'].to_s.include?('/journals/') && !p['dblp'].include?('/corr/') ? 'citation_journal_title' : 'citation_conference_title'
    extra += '<meta name="'+citation_venue+'" content="'+esc(venue(p))+'">'
  end
  extra += '<meta name="citation_pdf_url" content="'+esc(pdf_url)+'">' unless pdf_url.empty?
  extra+='<script type="application/ld+json">'+JSON.generate({'@context'=>'https://schema.org','@type'=>'ScholarlyArticle','headline'=>p['title'],'author'=>p['authors'].map{|a|{'@type'=>'Person','name'=>a}},'datePublished'=>p['year'].to_s,'url'=>ORIGIN+'/papers/'+p['slug']+'/'}).gsub('<','\\u003c')+'</script>'
  body='<p class="back"><a href="/publications/">Publications</a></p><h1>'+esc(p['title'])+'</h1><p>'+esc(p['authors'].join(', '))+'.</p><p><em>'+esc(venue(p))+'</em></p>'
  body+='<p>'+esc(p['award'])+'</p>' if p['award']
  body+='<p class="resources">'+resources(p)+'</p>'
  body+='<section class="paper-overview" aria-labelledby="overview"><h2 id="overview">Contribution</h2><p>'+esc(p['plain_summary'])+'</p></section>' if p['plain_summary']
  if p['abstract'].to_s.strip.empty?
    body+='<p>The abstract is not available here yet. Please see the linked publication record.</p>'
  else
    body+='<h2>'+ (p['summary'] ? 'Summary' : 'Abstract') +'</h2>'+md(p['abstract'])
    body+='<p class="resources"><a href="'+esc(p['abstract_source'])+'">Abstract source</a></p>' if p['abstract_source']
  end
  page('/papers/'+p['slug']+'/',p['title'],p['title']+'. '+p['authors'].join(', ')+'. '+venue(p)+'.',body,extra)
end
students=source_body('group.md')
page('/genealogy/','Academic genealogy','Ashutosh Trivedi’s academic lineage through Marcin Jurdziński at Warwick and the PhD students he has advised.',File.read(File.join(ROOT, 'genealogy/page.html')), '<link rel="stylesheet" href="/assets/genealogy.css"><script type="module" src="/assets/genealogy.mjs"></script>')
page('/students/','People','Students, postdoctoral researchers, and alumni working with Ashutosh Trivedi in the CUPLV group at CU Boulder.','<h1>People</h1>'+students)
teaching=source_body('teaching.md')
page('/teaching/','Teaching','Courses taught by Ashutosh Trivedi at CU Boulder and IIT Bombay, including theory of computation, reinforcement learning, and cyber-physical systems.','<h1>Teaching</h1>'+teaching)
page('/talks/hyperproperties/','Hyperproperties for Privacy, Fairness, and Legal Requirements','An interactive article by Ashutosh Trivedi on hyperproperties, noninterference, opacity, fairness, and relational software testing.',File.read(File.join(SRC,'talks/hyperproperties.html')), '<link rel="stylesheet" href="/assets/talks/hyperproperties.css"><script type="module" src="/assets/talks/hyperproperties.mjs"></script>')
cdc_talks = <<~HTML
<section aria-labelledby="cdc-2026">
<h2 id="cdc-2026">IEEE Conference on Decision and Control (CDC 2026)</h2>
<p>Hawaiʻi · <time datetime="2026-12">December 2026</time></p>
<article id="imdp-verification">
<h3>Automata-Theoretic Verification of Interval Markov Decision Processes</h3>
<p>Sarvin Bahmani, Soumyajit Paul, Sven Schewe, Sadegh Soudjani, and Ashutosh Trivedi</p>
<p>We show that good-for-MDP automata suffice when uncertainty in transition probabilities preserves the transition graph. For general interval MDPs, good-for-games automata suffice. Our benchmarks include models with up to 14.9 million transitions.</p>
<p><a href="/assets/talks/cdc-2026-imdp-verification.pdf">IMDP verification slides (PDF, 2.2 MB)</a></p>
</article>
<article id="duplex">
<h3>Duplex Method for Stochastic Games</h3>
<p>Daniele Dell’Erba, Sven Schewe, and Ashutosh Trivedi</p>
<p>Duplex solves discounted stochastic games by selecting a joint strategy after each improving pivot. This avoids solving a full linear program at every strategy update.</p>
<p>Presented by Daniele Dell’Erba on <time datetime="2026-12-18">December 18</time>. <a href="/assets/talks/cdc-2026-duplex.pdf">Duplex slides (PDF, 552 KB)</a></p>
</article>
</section>
HTML
page('/talks/','Talks','Talks and available presentation materials from Ashutosh Trivedi’s research.','<h1>Talks</h1>'+cdc_talks+'<h2>Seminars</h2><article id="beyond-the-bytes-2026"><h3><a href="https://calendar.colorado.edu/event/beyond-the-bytes-ashutosh-trivedi-on-how-do-we-know-an-algorithm-is-treating-us-fairly">How do we know an algorithm is treating us fairly?</a></h3><p>Beyond the Bytes faculty speaker series, University of Colorado Boulder<br><time datetime="2026-09-14">Monday, September 14, 2026</time></p><p>Hyperproperties for fairness, privacy, and legal compliance, with examples from machine learning, autonomous systems, and tax-preparation software.</p><p><a href="/assets/talks/beyond-the-bytes-2026-09-14.pdf">Slides with references (PDF, 23 MB)</a> · <a href="https://calendar.colorado.edu/event/beyond-the-bytes-ashutosh-trivedi-on-how-do-we-know-an-algorithm-is-treating-us-fairly">Event details</a></p></article><article><h3><a href="/talks/hyperproperties/">Hyperproperties</a></h3><p><a href="/talks/hyperproperties/">Read the interactive article</a> · <a href="/assets/talks/hyperproperties.pdf">Slides (PDF)</a></p><p>DIMAP seminar, University of Warwick<br><time datetime="2025-06">June 2025</time></p></article><h2>Presentation materials</h2><article><h3>Uncovering Discrimination Clusters: Quantifying and Explaining Systematic Fairness Violations</h3><p>ASE 2025</p><p><a href="/assets/papers/2025-ase-discrimination-clusters.pptx">Slides (PowerPoint)</a> · <a href="/papers/2025-ase-discrimination-clusters/">Paper and authors</a></p></article>')
page('/cv/','Curriculum Vitae','Selected curriculum vitae of Ashutosh Trivedi, Associate Professor of Computer Science at CU Boulder. Updated December 2026.','<h1>Curriculum Vitae</h1>'+source_body('cv.md'))
page('/news/','News','Dated research, teaching, student, and award announcements from Ashutosh Trivedi.','<h1>News</h1>'+news_rows(NEWS))
page('/bio/','Biography','Academic biography of Ashutosh Trivedi.','<h1>Biography</h1>'+source_body('bio.md'))
page('/contact/','Contact','Contact Ashutosh Trivedi at the University of Colorado Boulder.','<h1>Contact</h1>'+source_body('contact.md'))
# Keep the former group URL useful on hosts without redirect support.
page('/group/','Students / People','Students, postdoctoral researchers, and alumni of Ashutosh Trivedi.','<h1>Students / People</h1><p>The group page is now at <a href="/students/">Students / People</a>.</p>')
group=File.join(OUT,'group/index.html')
File.write(group,File.read(group).sub('<link rel="canonical" href="'+ORIGIN+'/group/">','<link rel="canonical" href="'+ORIGIN+'/students/">'))
FileUtils.cp(File.join(OUT,'assets/AshutoshTrivedi_CV.pdf'),File.join(OUT,'AshutoshTrivedi_CV.pdf'))
announcement=File.read(File.join(SRC,'open-positions/cardiac-digital-twin-rl-2026.html'))[/<body>(.*?)<\/body>/m,1].sub(/<h1>.*?<\/h1>/m,'')
page('/open-positions/cardiac-digital-twin-rl-2026.html','Two student research assistant positions — medical device research','Two student research assistant positions at CU Boulder in medical device research, cardiac digital twins, and reinforcement learning.','<h1>Student Research Assistant (2 Positions)</h1><p><strong>Medical device research · Posted October 20, 2026</strong></p>'+announcement)
Dir[File.join(SRC,'tags/*.md')].each do |f|
  data=YAML.load(File.read(f).split(/^---\s*$\n?/)[1])
  slug=File.basename(f,'.md'); tag=slug.downcase
  list=PAPERS.select{|p|p['tags'].any?{|t|t.downcase==tag}}
  path=data['permalink'] || '/tags/'+slug+'/'
  page(path,data['title'] || slug,'Publications by Ashutosh Trivedi in '+slug+'.','<h1>'+esc(data['title'] || slug)+'</h1><ol class="publications">'+list.map{|p|entry(p)}.join+'</ol>')
end
page('/tags/','Publication topics','Browse Ashutosh Trivedi’s publications by topic.','<h1>Publication topics</h1><ul>'+$routes.select{|p|p.start_with?('/tags/')}.map{|p|'<li><a href="'+p+'">'+esc(p.split('/')[-1])+'</a></li>'}.join+'</ul>')
page('/404.html','Page not found','The requested page could not be found.','<h1>Page not found</h1><p>Please visit the <a href="/">homepage</a> or browse <a href="/publications/">publications</a>.</p>')
File.write(File.join(OUT,'sitemap.xml'), '<?xml version="1.0" encoding="UTF-8"?>' + "\n" + '<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">'+$routes.reject{|p|['/404.html','/group/'].include?(p)}.map{|p|'<url><loc>'+ORIGIN+p+'</loc></url>'}.join+'</urlset>')
File.write(File.join(OUT,'robots.txt'),"User-agent: *\nAllow: /\nSitemap: #{ORIGIN}/sitemap.xml\n")
File.write(File.join(OUT,'.nojekyll'),'')
puts "Generated #{$routes.length} static HTML pages."
