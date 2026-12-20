insert into users (
    username,
    name,
    surname,
    email,
    hashed_password,
    role_id,
    policy_agreement
) values ( -- Make sure how boolean values are written to DB as text or int
    'John', 'Doe', 'Havent seen anything', 'johndoe@mail.com', '$argon2id$v=19$m=65536,t=3,p=1$dvmNYTiTG8Ii3C2povKhPQ$rJ4gdYCF2mbU+aCPhe1r7llhwLJSKZFe6oFTAHD0Hrc', 2, 'True'
),(
    'Tom', 'Prince', 'tom', 'tomprince@mail.com', '$argon2id$v=19$m=65536,t=3,p=1$EJkbB3pm870pJB7VgyZIsg$H+1hFlYmIsBFw5hQAI4UOStZ1Ptgd8H7Yw/9GqNn4LQ', 2, 'True'
)
