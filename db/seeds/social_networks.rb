SeedProgress.log('Cargando catálogo de redes sociales')
SocialNetwork::DIRECTORY.each_with_index do |(code, (name, domain)), index|
  SocialNetwork.with_deleted.create_with(name:, icon: code, base_url: "https://#{domain}", position: index)
               .find_or_create_by!(code:)
end
