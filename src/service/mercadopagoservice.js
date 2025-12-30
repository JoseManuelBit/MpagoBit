// src/services/mercadopagoService.js
// Usando fetch directamente en lugar del SDK que tiene problemas con tokens de TEST
export const crearPreferencia = async (preferenceData) => {
  const response = await fetch('https://api.mercadopago.com/checkout/preferences', {
    method: 'POST',
    headers: {
      'Authorization': `Bearer ${process.env.ACCESS_TOKEN}`,
      'Content-Type': 'application/json'
    },
    body: JSON.stringify(preferenceData.body)
  });

  if (!response.ok) {
    const error = await response.json();
    throw new Error(JSON.stringify(error));
  }

  return await response.json();
};