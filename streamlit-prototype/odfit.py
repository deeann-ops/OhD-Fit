import streamlit as st
from datetime import date
import sqlite3
from pathlib import Path

st.set_page_config(page_title='OD FIT', page_icon='∞', layout='wide')
db = sqlite3.connect(Path(__file__).with_name('odfit.db'))
db.execute('CREATE TABLE IF NOT EXISTS logs (day TEXT, kind TEXT, name TEXT, amount REAL, calories REAL)')


def log(kind, name, amount, calories=0):
	db.execute('INSERT INTO logs VALUES (?, ?, ?, ?, ?)', (str(date.today()), kind, name, amount, calories))
	db.commit()


def total(kind, column='amount'):
	return db.execute(f'SELECT COALESCE(SUM({column}),0) FROM logs WHERE day=? AND kind=?', (str(date.today()), kind)).fetchone()[0]


themes = {'Electric': ('#101c29', '#a8ff36', '#27d9c5'), 'Ocean': ('#10233b', '#60a5fa', '#2dd4bf'), 'Balance': ('#142820', '#86efac', '#34d399')}
with st.sidebar:
	st.title('OD FIT')
	theme = st.selectbox('App theme', list(themes))
	page = st.radio('Navigation', ['Overview', 'Activity', 'Nutrition', 'Progress', 'Premium'])
bg, accent, teal = themes[theme]
st.markdown(f'''<style>
.stApp {{background: radial-gradient(ellipse at top right, {bg}, #090f18 75%); color:#f4f7fa;}}
[data-testid="stMetric"] {{background:linear-gradient(145deg,{bg},#172331); border:1px solid #314354; border-radius:18px; padding:20px;}}
[data-testid="stMetricValue"] {{color:{accent};}}
.odlogo {{font-size:48px;font-weight:900;letter-spacing:-5px;color:{accent};font-style:italic;}}
.tag {{color:{teal};letter-spacing:3px;font-size:12px;}}
</style><div class="odlogo">O∞D <span style="font-size:22px;letter-spacing:1px;color:{teal}">FIT</span></div><div class="tag">MOVE • FUEL • EVOLVE</div>''', unsafe_allow_html=True)

if page == 'Overview':
	st.header('Your daily performance')
	cols = st.columns(4)
	for col, label, value in zip(cols, ['Steps', 'Workout minutes', 'Water (oz)', 'Food calories'], [total('steps'), total('workout'), total('water'), total('food', 'calories')]):
		col.metric(label, f'{value:,.0f}')
	st.subheader('Daily movement')
	st.progress(min(total('steps') / 10000, 1.0), text=f'{total("steps"):,.0f} / 10,000 steps')
	st.progress(min(total('water') / 85, 1.0), text=f'{total("water"):,.0f} / 85 oz water')
	st.caption('Starter goals; adjust in code to suit your needs.')
elif page == 'Activity':
	st.header('Log your activity')
	with st.form('activity'):
		steps = st.number_input('Additional steps', min_value=0, step=100)
		workout = st.selectbox('Workout', ['Walking', 'Strength training', 'Pilates', 'Yoga', 'Cycling', 'Other'])
		minutes = st.number_input('Workout minutes', min_value=0, step=5)
		water = st.number_input('Water (oz)', min_value=0.0, step=1.0)
		if st.form_submit_button('Save activity'):
			for kind, name, amount in [('steps', 'Steps', steps), ('workout', workout, minutes), ('water', 'Water', water)]:
				if amount:
					log(kind, name, amount)
			st.success('Activity saved.')
elif page == 'Nutrition':
	st.header('Food diary')
	# Example values: calories per 100 grams, typical serving grams.
	foods = {'Cooked chicken breast': (165, 85), 'Cooked white rice': (130, 158), 'Banana': (89, 118), 'Apple': (52, 182), 'Plain Greek yogurt (nonfat)': (59, 170), 'Cooked broccoli': (35, 156)}
	food = st.selectbox('Food directory', list(foods))
	unit = st.radio('Measurement', ['Grams', 'Ounces', 'Servings'], horizontal=True)
	amount = st.number_input('Quantity', min_value=0.0, value=1.0)
	kcal, serving = foods[food]
	grams = amount * {'Grams': 1, 'Ounces': 28.3495, 'Servings': serving}[unit]
	calories = grams * kcal / 100
	st.metric('Estimated calories', round(calories))
	if st.button('Log food') and amount > 0:
		log('food', food, grams, calories)
		st.success('Food saved.')
	st.caption('Sample directory only. Nutrition values are approximate.')
	st.write('Today’s food calories:', round(total('food', 'calories')))
elif page == 'Progress':
	st.header('Track your progress')
	weight = st.number_input('Weight (lb)', min_value=1.0, value=175.0)
	if st.button('Save weight'):
		log('weight', 'Weight', weight)
		st.success('Weight saved.')
	rows = db.execute("SELECT day, amount FROM logs WHERE kind='weight' ORDER BY rowid").fetchall()
	if rows:
		import pandas as pd
		st.line_chart(pd.DataFrame(rows, columns=['Date', 'Weight (lb)']).groupby('Date').last())
	else:
		st.info('Log your first weight to start your chart.')
else:
	st.header('OD FIT Premium')
	st.subheader('$9.99 / month')
	st.write('AI food assistant • Recipe discovery • Personalized meal ideas')
	st.info('Coming soon: this prototype does not collect payments or connect to an AI service.')
