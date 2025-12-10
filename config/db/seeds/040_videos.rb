# frozen_string_literal: true

log "Creating videos..."

videos = relations[:videos]
taggings = relations[:taggings]
tags = relations[:tags]

return unless videos.count.zero?

admin_id = seed_state[:admin_id] || relations[:users].where(email: "ayder@gmail.com").one&.[](:id)
category_ids = seed_state[:category_ids]
tag_ids = seed_state[:tag_ids]

videos_data = [
  {
    slug: "what-is-behind-his-threat",
    title: {
      "en" => "What is behind his threat",
      "ua" => "Що за його загрозою стоїть",
      "ru" => "Что за его угрозой стоит",
      "pl" => "Co stoi za jego groźbą"
    },
    subtitle: {
      "en" => "We will not assess the military realism of this \"blitzkrieg\", we will discuss what lies behind its threat.",
      "ua" => "Не будемо оцінювати військову реалістичність цього \"бліцкригу\", обговоримо те, що за його загрозою варто.",
      "ru" => "Не будем оценивать военную реалистичность этого \"блицкрига\", обсудим то, что за его угрозой стоит.",
      "pl" => "Nie będziemy oceniać realizmu wojskowego tego \"blitzkriegu\", omówimy to, co stoi za jego groźbą."
    },
    description: {
      "en" => "Putin threatens to multiply by zero all agreements on the disengagement of forces. The goal is to force the authorities to accept \"Minsk-3\" on conditions dictated by Russia.",
      "ua" => "Путін погрожує помножити на нуль всі домовленості про розведення сил. Мета - примусити владу прийняти \"Мінськ-3\" на продиктованих Росією умовах.",
      "ru" => "Путин грозит помножить на ноль все договоренности о разведении сил. Цель – принудить власти принять \"Минск-3\" на продиктованных Россией условиях.",
      "pl" => "Putin grozi pomnożeniem przez zero wszystkich porozumień o rozdzieleniu sił. Celem jest zmuszenie władz do przyjęcia \"Mińska-3\" na warunkach dyktowanych przez Rosję."
    },
    featured: true,
    status: "published",
    published_at: Time.new(2015, 1, 9),
    category_slug: "media",
    tag_slugs: ["putin", "war", "ukraina"],
    video_url: "https://www.youtube.com/embed/dQw4w9WgXcQ",
    video_provider: "youtube"
  },
  {
    slug: "water-to-crimea-and-other-skrepa",
    title: {
      "en" => "Water to Crimea and other \"skrepa\" of malorosov in power",
      "ua" => "Вода в Крим і інші \"скріпи\" малоросів при владі",
      "ru" => "Вода в Крым и другие \"скрепы\" малоросов при власти",
      "pl" => "Woda na Krym i inne \"skrypy\" małorosów u władzy"
    },
    subtitle: {
      "en" => "Any water that Ukraine delivers to Crimea will be poured into the radiators of Russian tanks",
      "ua" => "Будь-яка вода, яку Україна доставить до Криму, буде залита в радіатори російських танків",
      "ru" => "Любая вода, которую Украина доставит в Крым, будет залита в радиаторы российских танков",
      "pl" => "Każda woda, którą Ukraina dostarczy na Krym, zostanie wlana do chłodnic rosyjskich czołgów"
    },
    description: {
      "en" => "Since 2014, there has not been a single Cabinet of Ministers in Ukraine in which at least one minister has not proposed to \"study the issue of resuming the supply of water to Crimea\".",
      "ua" => "З 2014 року в Україні не було жодного Кабміну, в якому \"випадково\" не трудився хоча б один міністр, який пропонував \"вивчити питання відновлення постачання води до Криму\".",
      "ru" => "С 2014 года в Украине не было ни одного Кабмина, в котором \"случайно\" не трудился хотя бы один министр, предлагавший \"изучить вопрос возобновления поставки воды в Крым\".",
      "pl" => "Od 2014 roku na Ukrainie nie było ani jednego rządu, w którym \"przypadkowo\" nie pracowałby przynajmniej jeden minister proponujący \"zbadać kwestię wznowienia dostaw wody na Krym\"."
    },
    featured: false,
    status: "published",
    published_at: Time.new(2016, 1, 9),
    category_slug: "politics",
    tag_slugs: ["krym", "war", "ukraina"],
    video_url: "https://www.youtube.com/embed/lM02vNMRRB0",
    video_provider: "youtube"
  },
  {
    slug: "march-of-veterans-deprived-of-citizenship",
    title: {
      "en" => "MARCH OF VETERANS DEPRIVED OF CITIZENSHIP ON THE DAY OF UKRAINE'S INDEPENDENCE?",
      "ua" => "МАРШ ВЕТЕРАНІВ, ПОЗБАВЛЕНИХ ГРОМАДЯНСТВА, В ДЕНЬ НЕЗАЛЕЖНОСТІ УКРАЇНИ?",
      "ru" => "МАРШ ВЕТЕРАНОВ, ЛИШЕННЫХ ГРАЖДАНСТВА, В ДЕНЬ НЕЗАВИСИМОСТИ УКРАИНЫ?",
      "pl" => "MARSZ WETERANÓW POZBAWIONYCH OBYWATELSTWA W DNIU NIEPODLEGŁOŚCI UKRAINY?"
    },
    subtitle: {
      "en" => "The state cannot set deliberately impracticable conditions before its citizens",
      "ua" => "Держава не може ставити перед своїми громадянами свідомо нездійсненних умов",
      "ru" => "Государство не может ставить перед своими гражданами заведомо невыполнимых условий",
      "pl" => "Państwo nie może stawiać przed swoimi obywatelami celowo niewykonalnych warunków"
    },
    description: {
      "en" => "Some kind of another Russian court showed \"mercy\" and reduced the term of imprisonment to the arrested general director of the ATR channel Lenur Islyamov from 19 years to 18 years.",
      "ua" => "Якийсь там черговий російський суд проявив \"милість\" і зменшив термін ув'язнення заарештованому генеральному директору каналу ATR Ленур Іслямова з 19 років аж до 18 років.",
      "ru" => "Какой-то там очередной российский суд проявил \"милость\" и снизил срок заключения арестованному генеральному директору канала ATR Ленуру Ислямову с 19 лет аж до 18 лет.",
      "pl" => "Jakiś kolejny rosyjski sąd okazał \"miłosierdzie\" i skrócił wyrok więzienia aresztowanemu dyrektorowi generalnemu kanału ATR Lenurowi Isljamowowi z 19 do 18 lat."
    },
    featured: false,
    status: "published",
    published_at: Time.new(2017, 1, 9),
    category_slug: "politics",
    tag_slugs: ["atr", "ukraina", "freedom"],
    video_url: "https://www.youtube.com/embed/9bZkp7q19f0",
    video_provider: "youtube"
  },
  {
    slug: "ukraine-needs-its-atatyurk",
    title: {
      "en" => "UKRAINE NEEDS ITS ATATYURK (possibly collective)",
      "ua" => "УКРАЇНІ ПОТРІБЕН СВІЙ АТАТЮРК (можливо, колективний)",
      "ru" => "УКРАИНЕ НУЖЕН СВОЙ АТАТЮРК (возможно, коллективный)",
      "pl" => "UKRAINA POTRZEBUJE SWOJEGO ATATURKA (być może zbiorowego)"
    },
    subtitle: {
      "en" => "Not a dictatorship, but an honest, effective, patriotic military-political elite",
      "ua" => "Не диктатура, а чесна, ефективна, патріотична військово-політична еліта",
      "ru" => "Не диктатура, а честная, эффективная, патриотическая военно-политическая элита",
      "pl" => "Nie dyktatura, ale uczciwa, skuteczna, patriotyczna elita wojskowo-polityczna"
    },
    description: {
      "en" => "Ukraine needs its own (possibly collective) Ataturk, in the best, rational sense. NOT a dictatorship, but an honest, effective, patriotic military-political elite.",
      "ua" => "Україні потрібен свій (можливо, колективний) Ататюрк, у самому хорошому, раціональному сенсі. Не диктатура, а чесна, ефективна, патріотична військово-політична еліта.",
      "ru" => "Украине нужен свой (возможно, коллективный) Ататюрк, в самом хорошем, рациональному смысле. НЕ диктатура, а честная, эффективная, патриотическая военно-политическая элита.",
      "pl" => "Ukraina potrzebuje swojego (być może zbiorowego) Ataturka, w najlepszym, racjonalnym znaczeniu. NIE dyktatury, ale uczciwej, skutecznej, patriotycznej elity wojskowo-politycznej."
    },
    featured: false,
    status: "published",
    published_at: Time.new(2018, 1, 9),
    category_slug: "politics",
    tag_slugs: ["ukraina", "freedom"],
    video_url: "https://www.youtube.com/embed/kJQP7kiw5Fk",
    video_provider: "youtube"
  }
]

videos_data.each do |video_data|
  id = SecureRandom.uuid
  category_id = category_ids[video_data[:category_slug]]
  video_tag_slugs = video_data[:tag_slugs] || []

  videos.insert(
    id: id,
    slug: video_data[:slug],
    title: Sequel.pg_jsonb(video_data[:title]),
    subtitle: Sequel.pg_jsonb(video_data[:subtitle]),
    description: Sequel.pg_jsonb(video_data[:description]),
    video_url: video_data[:video_url],
    video_provider: video_data[:video_provider],
    author_id: admin_id,
    category_id: category_id,
    featured: video_data[:featured],
    status: video_data[:status],
    published_at: video_data[:published_at],
    published_by_id: admin_id
  )

  seed_state[:video_ids] << id

  # Create taggings
  video_tag_slugs.each do |tag_slug|
    next unless tag_ids[tag_slug]

    taggings.insert(
      id: SecureRandom.uuid,
      tag_id: tag_ids[tag_slug],
      taggable_type: "Video",
      taggable_id: id
    )
    tags.where(id: tag_ids[tag_slug]).update(taggings_count: Sequel[:taggings_count] + 1)
  end
end

log "  Created #{videos.count} videos"
