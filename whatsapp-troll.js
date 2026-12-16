
const { execFileSync } = require('child_process');
const path = require('path');

let chamadaAnterior = false;
let contatoAnterior = '';

const script = path.join(__dirname, 'detectar-contato.ps1');

console.log('================================');
console.log('   WHATSAPP TROLL - MONITOR');
console.log('================================');
console.log('Monitoramento iniciado...\n');

setInterval(() => {
    try {
        const resultado = execFileSync(
            'powershell.exe',
            [
                '-NoProfile',
                '-ExecutionPolicy',
                'Bypass',
                '-File',
                script
            ],
            {
                encoding: 'utf8',
                timeout: 5000,
                windowsHide: true
            }
        );

        const textos = resultado
            .split(/\r?\n/)
            .map(t => t.trim())
            .filter(Boolean);

        const emChamada = textos.includes('Voice call');

        const contato = textos.find(t =>
            ![
                'WhatsApp',
                'Voice call',
                'Accept',
                'Decline call',
                'Mute microphone',
                'Device settings'
            ].includes(t)
        ) || '';

        if (emChamada && !chamadaAnterior) {
            console.log('\n📞 NOVA CHAMADA DETECTADA!');
            console.log('Contato:', contato || 'Não identificado');
        }

        if (emChamada && chamadaAnterior &&
            contato !== contatoAnterior) {
            console.log('Contato atualizado:', contato);
        }

        if (!emChamada && chamadaAnterior) {
            console.log('\n📴 Chamada encerrada!');
        }

        chamadaAnterior = emChamada;
        contatoAnterior = emChamada ? contato : '';

    } catch (erro) {
        console.log('Erro na leitura:', erro.message);
    }
}, 1500);
