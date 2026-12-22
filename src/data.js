// One free Unsplash photo per perfume, p1 to p25 in order. Unbranded bottles only.
const imageIds = [
  'photo-1743309043742-9b4976a16478',
  'photo-1615108395437-df128ad79e80',
  'photo-1638295916768-459f6cf440bc',
  'photo-1733660227168-444e3c751a1e',
  'photo-1613521076081-2820f9746a2d',
  'photo-1608721279136-cd41b752fa41',
  'photo-1622618991746-fe6004db3a47',
  'photo-1716857591457-7d7fa45199c6',
  'photo-1784924247174-e8e52265a013',
  'photo-1590736704728-f4730bb30770',
  'photo-1594125311687-3b1b3eafa9f4',
  'photo-1733660227163-01bc46e0d7d7',
  'photo-1647507653704-bde7f2d6dbf0',
  'photo-1571206508927-2ef3026ada5d',
  'photo-1572566202186-611ceb4042f0',
  'photo-1705899844877-81bb0a0665c1',
  'photo-1784183972601-17a1b00ea05e',
  'photo-1588405748880-12d1d2a59f75',
  'photo-1718466044521-d38654f3ba0a',
  'photo-1760920250029-36af9369a0bb',
  'photo-1720423514789-15a33e59fc81',
  'photo-1515377905703-c4788e51af15',
  'photo-1720423738890-37689a6f6b95',
  'photo-1602928298849-325cec8771c0',
  'photo-1709662217788-6a8a1b31562a'
]
const rows = [
 ['Velvet Dusk','Maison Étoile','Woody','Unisex',['sandalwood','amber','cedar'],[499,899,1399]], ['Petal Theory','Aurelia','Floral','Women',['rose','jasmine','white musk'],[449,849,1299]], ['Citrus No. 8','Atelier Sol','Fresh','Unisex',['bergamot','neroli','vetiver'],[399,749,1199]], ['Ember & Oud','Saffron House','Woody','Men',['oud','smoked wood','saffron'],[599,1099,1699]], ['Sunday Bloom','Aurelia','Floral','Women',['peony','pear','soft musk'],[429,799,1249]],
 ['Coastal Air','Blue Hour','Fresh','Men',['sea salt','lemon','driftwood'],[379,729,1099]], ['Spice Letters','Saffron House','Spicy','Unisex',['cardamom','pink pepper','vanilla'],[499,949,1499]], ['Fig Season','Maison Étoile','Fresh','Women',['fig','green tea','cedar'],[459,879,1349]], ['Midnight Cedar','North & Pine','Woody','Men',['cedar','patchouli','amber'],[549,999,1549]], ['Rosewater Muse','Aurelia','Floral','Women',['damask rose','lychee','musk'],[479,899,1399]],
 ['Green Reverie','Moss & Stone','Fresh','Unisex',['basil','crushed leaves','citrus'],[399,769,1199]], ['Golden Hour','Solstice','Floral','Women',['orange blossom','honey','vanilla'],[499,949,1449]], ['Black Pepper No. 4','North & Pine','Spicy','Men',['black pepper','leather','tonka'],[529,999,1549]], ['Cloud Nine','Blue Hour','Fresh','Unisex',['white tea','lily','clean musk'],[429,819,1299]], ['Velvet Orchid','Maison Étoile','Floral','Women',['orchid','cocoa','sandalwood'],[579,1099,1699]],
 ['Desert Rain','Saffron House','Woody','Unisex',['dry amber','oud','rain accord'],[599,1149,1749]], ['Lemon Library','Atelier Sol','Fresh','Women',['lemon zest','basil','cedar'],[379,749,1149]], ['After Hours','Noir Atelier','Spicy','Men',['rum','tobacco','vanilla'],[549,1049,1599]], ['Wild Petals','Moss & Stone','Floral','Unisex',['jasmine','green mandarin','moss'],[449,869,1349]], ['Soft Focus','Noir Atelier','Woody','Women',['iris','cashmere wood','musk'],[529,999,1549]],
 ['Monsoon Skin','Blue Hour','Fresh','Unisex',['rainwater','vetiver','lime'],[399,769,1199]], ['Amber Archive','Solstice','Woody','Men',['amber','incense','cedar'],[579,1099,1699]], ['Pink Pepper Club','Atelier Sol','Spicy','Women',['pink pepper','raspberry','rose'],[469,899,1399]], ['Quiet Garden','Moss & Stone','Floral','Unisex',['fig leaf','jasmine','moss'],[429,829,1299]], ['Saffron Smoke','Saffron House','Spicy','Men',['saffron','smoke','leather'],[599,1149,1749]]
]
export const initialProducts = rows.map((r,i)=>({
  id:'p'+(i+1), name:r[0], brand:r[1], family:r[2], gender:r[3], top:r[4][0], heart:r[4][1], base:r[4][2], notes:r[4],
  image:'https://images.unsplash.com/'+imageIds[i]+'?auto=format&fit=crop&w=900&q=85', featured:i<4,
  sample_price:99,sample_stock:25,
  sizes:[30,50,100].map((ml,j)=>({ml,price:r[5][j],stock:12+(i*7+j*5)%28}))
}))
export const families=['Floral','Woody','Fresh','Spicy']

