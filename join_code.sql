select
    c.id,
	birthday,
	n.name,
	g.tipe as "gender",
    con.continent,
	cou.country,
	st.state,
	ci.city
from customers as c
join continent as con ON con.id = c.continent_id
join names     as n   on n.id = c.name_id
join gender    as g   ON g.id = c.gender_id
join countrys  as cou ON cou.id = c.country_id
join states    as st  ON st.id = c.state_id
join citys     as ci  ON ci.id = c.city_id
