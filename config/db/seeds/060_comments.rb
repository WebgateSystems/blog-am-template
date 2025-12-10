# frozen_string_literal: true

log "Creating comments..."

comments = relations[:comments]
posts = relations[:posts]

return unless comments.count.zero?

first_post = posts.first
return unless first_post

admin_id = seed_state[:admin_id] || relations[:users].where(email: "ayder@gmail.com").one&.[](:id)
author_id = seed_state[:author_id] || relations[:users].where(email: "john@example.com").one&.[](:id) || admin_id

# First comment
comment1_id = SecureRandom.uuid
comments.insert(
  id: comment1_id,
  user_id: admin_id,
  commentable_type: "Post",
  commentable_id: first_post[:id],
  content: "Кроме этого \"мирного\" ультиматума, Кремль продолжает наступление – пока медийное – на крымском направлении. Ему не дает покоя то, что Верховная Рада, Правительство, Президент, наконец, разблокировали государственную поддержку телеканалу ATR, что про воду в Крым больше нигде на официальном уровне не говорится, как и о снятии с России каких-либо санкций.",
  status: "approved",
  approved_at: Time.now,
  approved_by_id: admin_id
)

# Second comment
comment2_id = SecureRandom.uuid
comments.insert(
  id: comment2_id,
  user_id: author_id,
  commentable_type: "Post",
  commentable_id: first_post[:id],
  content: "То есть – задание, поставленное Кремлем своим агентам влияния и медиадиверсантам в Украине, провалено. Но \"боевая\" задача для них осталась. А Меджлис крымскотатарского народа, телеканал ATR и лично его гендиректор Ленур Ислямов как координатор Гражданской блокады Крыма 2015 года являются теми важнейшими мишенями.",
  status: "approved",
  approved_at: Time.now,
  approved_by_id: admin_id
)

# Reply to first comment
comments.insert(
  id: SecureRandom.uuid,
  user_id: author_id,
  parent_id: comment1_id,
  commentable_type: "Post",
  commentable_id: first_post[:id],
  content: "Дякую за коментар! Ви абсолютно праві щодо медійного наступу.",
  status: "approved",
  approved_at: Time.now,
  approved_by_id: admin_id
)

# Guest comment
comments.insert(
  id: SecureRandom.uuid,
  guest_name: "Павло Бабченко",
  guest_email: "pavlo@example.com",
  commentable_type: "Post",
  commentable_id: first_post[:id],
  content: "Поэтому сегодня на пресс-конференции президента представитель телеканализации под названием \"НАШ\" публично протранслировал Владимиру Зеленскому ложь о том, что якобы Ленур Ислямов – гражданин России.",
  status: "approved",
  approved_at: Time.now,
  approved_by_id: admin_id
)

log "  Created #{comments.count} comments"
