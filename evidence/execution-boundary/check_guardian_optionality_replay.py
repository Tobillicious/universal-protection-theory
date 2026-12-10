"""Disposable local test, not an operator/deployment action."""
import copy, hashlib, json, tempfile
from pathlib import Path
from cryptography.hazmat.primitives.asymmetric.ed25519 import Ed25519PrivateKey
from koru_ed25519_permit import issue_ed25519
from koru_shadow import digest
from koru_synthetic_effect_gate import SyntheticEffectGate
from koru_protected_fs_sink import ProtectedFilesystemSink
from test_koru_shadow import fixtures

def exercise(mode, now=21):
    with tempfile.TemporaryDirectory(prefix='upt-optionality-') as tmp:
        base=Path(tmp)
        effects=base/'effects'; effects.mkdir(mode=0o700)
        old, trust=fixtures()
        fresh={**old, 'generation':5, 'event_id':'evt-75', 'idempotency_key':'idem-75', 'witness_ref':'witness-75'}
        trust['witnesses']['witness-75']={**trust['witnesses']['witness-74'], 'event_digest':digest(fresh)}
        # Only disposable keys and preregistered synthetic fixture witnesses.
        key=Ed25519PrivateKey.generate()
        permit=issue_ed25519(key, issuer='test', event=fresh, expires_at=100)
        old_permit=issue_ed25519(key, issuer='test', event=old, expires_at=100)
        gate=SyntheticEffectGate(str(base/'db.sqlite'),
            **{k:trust[k] for k in ['contexts','signatures','witnesses','authorities','provenances']},
            context_ref='ctx-one', generation=3, ed25519_public_key=key.public_key(), permit_issuer='test')
        sink=ProtectedFilesystemSink(gate,str(effects))
        try:
            gate.hold(4)
            held=gate.apply(old,now=20,permit=old_permit)['code']
            assert held=='held' and not list(effects.iterdir())
            if mode=='revoked': gate.revoke_authority('auth-lesson')
            if mode=='idle':
                return {'held':held,'marker_count':len(list(effects.iterdir())),'records':gate.record_count()}
            gate.release(5)
            stale=gate.apply(old,now=20,permit=old_permit)['code']
            admission=gate.apply(fresh,now=now,permit=permit)
            effect=sink.apply_marker(fresh,now=now,permit=permit)
            markers=list(effects.iterdir())
            result={'held':held,'old_request':stale,'admission':admission['code'],'effect':effect['code'],'marker_count':len(markers),'records':gate.record_count()}
            if markers:
                assert len(markers)==1 and markers[0].stat().st_size==0
                result['repeat']=sink.apply_marker(fresh,now=now,permit=permit)['code']
            return result
        finally:
            sink.close(); gate.close()

if __name__=='__main__':
    results={m:exercise(m) for m in ['idle','resume','revoked']}
    results['expired']=exercise('resume',now=100)
    print(json.dumps(results,indent=2,sort_keys=True))
    assert results['idle']['marker_count']==0
    assert results['resume']['marker_count']==1
    assert results['resume']['repeat']=='marker_already_applied'
    assert results['revoked']['marker_count']==0
    assert results['expired']['marker_count']==0
