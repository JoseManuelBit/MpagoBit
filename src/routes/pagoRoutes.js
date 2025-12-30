// src/routes/pagoRoutes.js
import { Router } from 'express';
import * as ctrl from '../controllers/pagoController.js';

const router = Router();

router.post('/crear-pago', ctrl.crearPago);
router.post('/webhook', ctrl.webhook);
router.post('/anular/:nroInterno', ctrl.anularPago);
router.get('/estado/:nroInterno', ctrl.consultarEstado);
router.get('/qr/:nroInterno', ctrl.generarQR);
router.get('/retorno/success', ctrl.retornoSuccess);
router.get('/retorno/failure', ctrl.retornoFailure);
router.get('/retorno/pending', ctrl.retornoPending);

export default router;