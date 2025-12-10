# frozen_string_literal: true

log "Creating partners..."

partners = relations[:partners]

return unless partners.count.zero?

partners_data = [
  {
    name: "LibreMedia",
    slug: "libremedia",
    url: "https://libremedia.org",
    logo_svg: '<svg width="110" height="50" viewBox="0 0 110 50" fill="none" xmlns="http://www.w3.org/2000/svg"><text x="5" y="35" font-family="Arial Black" font-size="24" fill="white">LIBRE</text><text x="5" y="48" font-family="Arial" font-size="10" fill="white">MEDIA</text></svg>',
    description: {
      en: "LibreMedia is a global platform for free and independent journalism. We support bloggers and journalists in their mission to deliver truth to the world.",
      ua: "LibreMedia — це глобальна платформа для вільної та незалежної журналістики. Ми підтримуємо блогерів та журналістів у їхній місії донести правду до світу.",
      ru: "LibreMedia — глобальная платформа для свободной и независимой журналистики. Мы поддерживаем блогеров и журналистов в их миссии донести правду до мира.",
      pl: "LibreMedia to globalna platforma dla wolnego i niezależnego dziennikarstwa. Wspieramy blogerów i dziennikarzy w ich misji dostarczania prawdy światu."
    },
    position: 1
  },
  {
    name: "BBC",
    slug: "bbc",
    url: "https://www.bbc.com",
    logo_svg: '<svg width="110" height="50" viewBox="0 0 110 50" fill="none" xmlns="http://www.w3.org/2000/svg"><rect x="5" y="10" width="30" height="30" fill="white"/><rect x="40" y="10" width="30" height="30" fill="white"/><rect x="75" y="10" width="30" height="30" fill="white"/><text x="12" y="32" font-family="Arial Black" font-size="20" fill="black">B</text><text x="47" y="32" font-family="Arial Black" font-size="20" fill="black">B</text><text x="82" y="32" font-family="Arial Black" font-size="20" fill="black">C</text></svg>',
    description: {
      en: "The British Broadcasting Corporation (BBC) is the national broadcaster of the United Kingdom. Founded in 1922, it is the world's oldest national broadcaster.",
      ua: "Британська телерадіомовна корпорація (BBC) — національний мовник Великої Британії. Заснована в 1922 році, є найстарішим національним мовником у світі.",
      ru: "Британская вещательная корпорация (BBC) — национальный вещатель Великобритании. Основана в 1922 году, является старейшим национальным вещателем в мире.",
      pl: "British Broadcasting Corporation (BBC) to narodowy nadawca Wielkiej Brytanii. Założona w 1922 roku, jest najstarszym narodowym nadawcą na świecie."
    },
    position: 2
  },
  {
    name: "CNN",
    slug: "cnn",
    url: "https://www.cnn.com",
    logo_svg: '<svg width="110" height="50" viewBox="0 0 110 50" fill="none" xmlns="http://www.w3.org/2000/svg"><text x="10" y="38" font-family="Arial Black" font-size="32" fill="#CC0000">CNN</text></svg>',
    description: {
      en: "Cable News Network (CNN) is a multinational news channel and website. CNN was the first television channel to provide 24-hour news coverage.",
      ua: "Cable News Network (CNN) — це міжнародний новинний канал і вебсайт. CNN був першим телеканалом, що забезпечував цілодобове висвітлення новин.",
      ru: "Cable News Network (CNN) — международный новостной канал и веб-сайт. CNN был первым телеканалом, обеспечивавшим круглосуточное освещение новостей.",
      pl: "Cable News Network (CNN) to międzynarodowy kanał informacyjny i strona internetowa. CNN był pierwszym kanałem telewizyjnym oferującym całodobowe wiadomości."
    },
    position: 3
  },
  {
    name: "The Guardian",
    slug: "guardian",
    url: "https://www.theguardian.com",
    logo_svg: '<svg width="110" height="50" viewBox="0 0 110 50" fill="none" xmlns="http://www.w3.org/2000/svg"><text x="5" y="25" font-family="Georgia" font-size="14" fill="white">The</text><text x="5" y="42" font-family="Georgia" font-weight="bold" font-size="18" fill="white">Guardian</text></svg>',
    description: {
      en: "The Guardian is a British daily newspaper founded in 1821. Known for its quality journalism and liberal editorial stance.",
      ua: "The Guardian — британська щоденна газета, заснована в 1821 році. Відома своєю якісною журналістикою та ліберальною редакційною позицією.",
      ru: "The Guardian — британская ежедневная газета, основанная в 1821 году. Известная качественной журналистикой и либеральной редакционной позицией.",
      pl: "The Guardian to brytyjski dziennik założony w 1821 roku. Znany z jakościowego dziennikarstwa i liberalnego stanowiska redakcyjnego."
    },
    position: 4
  },
  {
    name: "Washington Post",
    slug: "washington-post",
    url: "https://www.washingtonpost.com",
    logo_svg: '<svg width="110" height="50" viewBox="0 0 110 50" fill="none" xmlns="http://www.w3.org/2000/svg"><text x="5" y="20" font-family="Times New Roman" font-size="11" fill="white">The</text><text x="5" y="35" font-family="Old English Text MT, Georgia" font-size="14" fill="white">Washington</text><text x="5" y="48" font-family="Old English Text MT, Georgia" font-size="14" fill="white">Post</text></svg>',
    description: {
      en: "The Washington Post is an American daily newspaper published in Washington, D.C. It has won 69 Pulitzer Prizes.",
      ua: "The Washington Post — американська щоденна газета, що видається у Вашингтоні. Газета отримала 69 Пулітцерівських премій.",
      ru: "The Washington Post — американская ежедневная газета, издающаяся в Вашингтоне. Газета получила 69 Пулитцеровских премий.",
      pl: "The Washington Post to amerykański dziennik wydawany w Waszyngtonie. Gazeta zdobyła 69 nagród Pulitzera."
    },
    position: 5
  },
  {
    name: "The Atlantic",
    slug: "atlantic",
    url: "https://www.theatlantic.com",
    logo_svg: '<svg width="110" height="50" viewBox="0 0 110 50" fill="none" xmlns="http://www.w3.org/2000/svg"><text x="10" y="20" font-family="Georgia" font-size="10" fill="white">THE</text><text x="10" y="38" font-family="Georgia" font-size="18" fill="white">ATLANTIC</text></svg>',
    description: {
      en: "The Atlantic is an American magazine and multi-platform publisher founded in 1857. It covers news, politics, culture, and technology.",
      ua: "The Atlantic — американський журнал і мультиплатформний видавець, заснований у 1857 році. Висвітлює новини, політику, культуру, технології.",
      ru: "The Atlantic — американский журнал и мультиплатформный издатель, основанный в 1857 году. Освещает новости, политику, культуру, технологии.",
      pl: "The Atlantic to amerykański magazyn i wydawca multiplatformowy założony w 1857 roku. Obejmuje wiadomości, politykę, kulturę, technologię."
    },
    position: 6
  }
]

partners_data.each do |partner_data|
  partners.insert(
    id: SecureRandom.uuid,
    name: partner_data[:name],
    slug: partner_data[:slug],
    url: partner_data[:url],
    logo_svg: partner_data[:logo_svg],
    description: Sequel.pg_jsonb(partner_data[:description]),
    position: partner_data[:position],
    active: true
  )
end

log "  Created #{partners.count} partners"
