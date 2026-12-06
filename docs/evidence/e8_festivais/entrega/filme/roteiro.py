"""Frame-accurate edit, in playable seconds. The right bound is exclusive.
The chapter number is a change of season or destination on the title plate.
"""
# name, date/setting
PLATES = [
 ('Lunavale','UM ANO DE FESTAS'),
 ('Correio de Volta','4 DE PRIMAVERA   /   PRAÇA DE LUNAVALE'),
 ('Varal das Estampas','13 DE PRIMAVERA   /   VERDELUME'),
 ('Barquinhos do Remanso','5 DE VERÃO   /   LAGO SERENO'),
 ('Cantoria da Pedreira','5 DE OUTONO   /   PEDRA CLARA'),
 ('Noite dos Caldos','4 DE INVERNO   /   BREJO MANSO'),
 ('Álbum do recomeço','FAZENDA   /   4 DE INVERNO'),
 ('Lunavale','RAÍZES DO AMANHÃ'),
]
# Sections of the original scores. The opening of each guest melody coincides
# with arrival in the corresponding region. The final waltz lingers at home.
SONGS = {
 0:('dois_enderecos',0.),
 2:('avesso_da_folha',13.42),
 3:('vento_de_traves',16.24),
 4:('a_pedra_rachada',.0),
 5:('a_ultima_concha',34.75),
}
# front: screen-fitted, alcove: small interior, others: crop x,y,w,h.
# begin, finish, scene, plate, dissolve into next (frames)
EDITS = [
 ('opening_lights+2','opening_lights+123','wide',0,12),
 ('opening_farm+14','opening_farm_path+65','porch',None,10),
 ('post_walk-8','post_welcome-7','scene',1,0),
 ('post_sort5-10','post_keep+61','table',None,10),
 ('post_message+1','post_message+117','letter',None,7),
 ('post_invite-8','post_sealed+19','letter',None,12),
 ('coffee_sugar-5','coffee_answer+52','letter',None,16),
 ('linen_walk-6','linen_welcome-14','scene',2,0),
 ('linen_matrix2+6','linen_review+63','table',None,11),
 ('boats_walk-17','boats_welcome-15','scene',3,0),
 ('boats_sail-29','boats_lap91+25','table',None,6),
 ('boats_lap631+25','boats_review+65','table',None,11),
 ('stones_market-16','stones_counter-13','scene',4,0),
 ('stones_goods+9','stones_bought+65','table',None,7),
 ('stones_walk+13','stones_welcome-19','scene',None,0),
 ('stones_phrase-13','stones_compare+33','table',None,5),
 ('stones_compose0-5','stones_review+37','table',None,13),
 ('broth_walk-7','broth_welcome-3','scene',5,0),
 ('broth_vessel2+3','broth_review-1','table',None,7),
 ('broth_farewell+2','broth_farewell+62','scene',None,14),
 ('home_walk-24','home_shelf-5','alcove',6,0),
 ('home_turn0-29','home_turn0+47','album',None,5),
 ('home_page3+17','home_page4-1','album',None,5),
 ('home_turn4-16','home_turn4+78','album',None,16),
 ('home_home+0','home_home+139','alcove',7,0),
]
# Extra room for the paper, the private writing, and the stone phrases.
QUIETER = {
 'post_sort5': -2.5, 'post_message': -3, 'post_invite': -3,
 'coffee_sugar':-3, 'linen_matrix2':-1.8,
 'stones_phrase':-12, 'stones_compose0':-12, 'home_page3':-10,
 'broth_vessel2':-2.5,
}

