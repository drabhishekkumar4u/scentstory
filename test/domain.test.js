import test from 'node:test'
import assert from 'node:assert/strict'
import { addCartLine, calculateSubtotal, changeCartQuantity, decrementStock, filterProducts } from '../src/domain.js'

const products = [
  { id:'cedar', name:'Cedar Rain', brand:'North', family:'Woody', gender:'Men', notes:['cedar','rain'], featured:true, sample_price:99, sample_stock:8, sizes:[{ml:30,price:500,stock:5},{ml:50,price:800,stock:3},{ml:100,price:1200,stock:2}] },
  { id:'rose', name:'Rose Day', brand:'Bloom', family:'Floral', gender:'Women', notes:['rose','pear'], featured:false, sample_price:99, sample_stock:6, sizes:[{ml:30,price:400,stock:4},{ml:50,price:700,stock:4},{ml:100,price:1000,stock:1}] }
]

test('filters by fragrance family, gender, notes and price together', () => {
  assert.deepEqual(filterProducts(products,{family:'Woody',gender:'Men',maxPrice:600}).map(p=>p.id),['cedar'])
  assert.deepEqual(filterProducts(products,{query:'rain'}).map(p=>p.id),['cedar'])
  assert.deepEqual(filterProducts(products,{family:'Woody',gender:'Women'}),[])
})

test('a selected size returns its own price and stock', () => {
  const line=addCartLine([],products[0],50).cart[0]
  assert.equal(line.price,800)
  assert.equal(line.ml,50)
})

test('adding a repeat item increments its matching size only and caps at stock', () => {
  let cart=addCartLine([],products[0],50).cart
  cart=addCartLine(cart,products[0],50).cart
  cart=addCartLine(cart,products[0],50).cart
  cart=addCartLine(cart,products[0],50).cart
  assert.equal(cart.length,1)
  assert.equal(cart[0].qty,3)
})

test('different bottle sizes remain separate cart lines', () => {
  let cart=addCartLine([],products[0],30).cart
  cart=addCartLine(cart,products[0],100).cart
  assert.deepEqual(cart.map(x=>x.ml),[30,100])
})

test('out of stock size cannot be added', () => {
  const out={...products[0],sizes:[{ml:30,price:500,stock:0}]}
  assert.equal(addCartLine([],out,30).added,false)
})

test('quantity controls remove a line when quantity reaches zero', () => {
  const cart=addCartLine([],products[1],30).cart
  assert.deepEqual(changeCartQuantity(cart,cart[0],0),[])
  assert.equal(changeCartQuantity(cart,cart[0],2)[0].qty,2)
})

test('subtotal includes the discovery set and gift wrap once each', () => {
  const cart=addCartLine([],products[0],50).cart
  assert.equal(calculateSubtotal(cart,true,true),1148)
})

test('stock reduction changes only the purchased perfume size', () => {
  const updated=decrementStock(products,[{productId:'cedar',ml:50,qty:2}])
  assert.deepEqual(updated[0].sizes.map(s=>s.stock),[5,1,2])
  assert.deepEqual(updated[1].sizes.map(s=>s.stock),[4,4,1])
})

test('sample purchase decrements sample inventory, not bottle inventory', () => {
  const cart=addCartLine([],products[0],2).cart
  const updated=decrementStock(products,cart)
  assert.equal(updated[0].sample_stock,7)
  assert.deepEqual(updated[0].sizes.map(s=>s.stock),[5,3,2])
})

test('three-item sample discovery set contributes ₹299 to total', () => {
  assert.equal(calculateSubtotal([],true,false),299)
})


test('discovery set uses one 2 ml sample of each chosen perfume, on top of single samples', () => {
  const cart=addCartLine([],products[0],2).cart
  const updated=decrementStock(products,cart,['cedar','rose'])
  assert.deepEqual(updated.map(p=>p.sample_stock),[6,5])
  assert.deepEqual(updated[0].sizes.map(s=>s.stock),[5,3,2])
})
