export function filterProducts(products, { query = '', family = 'All', gender = 'All', maxPrice = 2000, sort = 'featured' } = {}) {
  const needle = query.trim().toLowerCase()
  return products.filter(product => {
    const fields = [product.name, product.brand, product.family, product.gender, ...(product.notes || [])]
    const searchMatch = !needle || fields.join(' ').toLowerCase().includes(needle)
    const familyMatch = family === 'All' || product.family === family
    const genderMatch = gender === 'All' || product.gender === gender
    const sizes = product.sizes || []
    const priceMatch = sizes.length > 0 && Math.min(...sizes.map(size => size.price)) <= maxPrice
    return searchMatch && familyMatch && genderMatch && priceMatch
  }).sort((a, b) => {
    if (sort === 'low') return a.sizes[0].price - b.sizes[0].price
    if (sort === 'high') return b.sizes[0].price - a.sizes[0].price
    return Number(b.featured) - Number(a.featured)
  })
}

export function addCartLine(cart, product, ml) {
  const sample = ml === 2
  const size = product.sizes?.find(item => item.ml === ml)
  const stock = sample ? product.sample_stock : size?.stock
  const price = sample ? (product.sample_price ?? 99) : size?.price
  if (!stock || price == null) return { cart, added: false }
  const existing = cart.find(line => line.productId === product.id && line.ml === ml)
  if (existing) {
    return {
      cart: cart.map(line => line === existing ? { ...line, qty: Math.min(line.qty + 1, stock) } : line),
      added: true,
      sample
    }
  }
  return {
    cart: [...cart, { productId: product.id, ml, qty: 1, price, name: product.name, brand: product.brand, image: product.image }],
    added: true,
    sample
  }
}

export function changeCartQuantity(cart, line, quantity) {
  if (quantity < 1) return cart.filter(item => item !== line)
  return cart.map(item => item === line ? { ...item, qty: quantity } : item)
}

export function calculateSubtotal(cart, hasDiscoverySet, giftWrap) {
  return cart.reduce((sum, line) => sum + line.price * line.qty, 0) + (hasDiscoverySet ? 299 : 0) + (giftWrap ? 49 : 0)
}

// `discoverySet` is the list of product ids in the ₹299 set; each one uses up a 2 ml sample.
export function decrementStock(products, lines, discoverySet = []) {
  return products.map(product => {
    const purchasedSampleCount = lines.filter(line => line.productId === product.id && line.ml === 2).reduce((n, line) => n + line.qty, 0)
    return {
      ...product,
      sample_stock: (product.sample_stock || 0) - purchasedSampleCount - (discoverySet.includes(product.id) ? 1 : 0),
      sizes: (product.sizes || []).map(size => {
        const purchased = lines.filter(line => line.productId === product.id && line.ml === size.ml).reduce((n, line) => n + line.qty, 0)
        return purchased ? { ...size, stock: size.stock - purchased } : size
      })
    }
  })
}

