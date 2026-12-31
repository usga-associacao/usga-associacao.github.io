-- ============================================================
-- USGA - Lista pública de inscritos só enquanto o evento decorre
--
-- Até aqui a vista entregava os nomes de todos os eventos, mesmo já
-- realizados, a quem não tem login. Passa a devolver só os eventos com
-- estado "aberto" ou "fechado". Não apaga nada: o admin continua a ver
-- todas as inscrições (lê a tabela, não esta vista).
-- ============================================================

create or replace view public.inscritos_publicos
with (security_invoker = false) as
select i.evento_id,
       i.nome,
       coalesce(i.pais, 'Portugal') as pais,
       i.equipa,
       i.dorsal,
       i.data_confirmacao,
       i.data_inscricao,
       case when i.estado = 'confirmada' and i.pagamento_estado = 'validado'
            then 'confirmada' else 'pendente' end as estado_publico,
       i.prova_id,
       pr.nome as prova_nome
from public.inscricoes_evento i
join public.eventos e on e.id = i.evento_id and e.estado in ('aberto', 'fechado')
left join public.evento_provas pr on pr.id = i.prova_id
where i.estado <> all (array['rejeitada', 'cancelada']);

-- Confirmação: quantos nomes ficam públicos (0 se não houver evento a decorrer).
select count(*) as nomes_publicos from public.inscritos_publicos;
