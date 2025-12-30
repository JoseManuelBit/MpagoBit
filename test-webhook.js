const webhookData = {
  __simulacion: true,
  __nroInterno: "16226208",
  __estado: "approved",
  __payment_data: {
    id: "SIM-TEST-" + Date.now(),
    status: "approved",
    payment_type_id: "credit_card",
    payment_method_id: "visa",
    transaction_amount: 1500.00,
    date_created: new Date().toISOString(),
    date_approved: new Date().toISOString(),
    external_reference: "16226208"
  }
};

console.log('📤 Enviando webhook simulado...');
console.log(JSON.stringify(webhookData, null, 2));

try {
  const response = await fetch('http://localhost:3000/api/pagos/webhook', {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json'
    },
    body: JSON.stringify(webhookData)
  });

  const data = await response.json();
  console.log('\n✅ Respuesta del servidor:');
  console.log(JSON.stringify(data, null, 2));
  console.log('\nStatus:', response.status);
} catch (error) {
  console.error('❌ Error:', error.message);
}
