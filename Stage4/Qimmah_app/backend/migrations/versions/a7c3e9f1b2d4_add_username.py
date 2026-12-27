"""add username to users and pending_users"""
from alembic import op
import sqlalchemy as sa

revision = 'a7c3e9f1b2d4'
down_revision = 'd41f0a7be2c3'
branch_labels = None
depends_on = None


def upgrade():
    op.add_column('pending_users', sa.Column('username', sa.String(30), nullable=True))
    op.add_column('users', sa.Column('username', sa.String(30), nullable=True))
    op.create_unique_constraint('uq_users_username', 'users', ['username'])


def downgrade():
    op.drop_constraint('uq_users_username', 'users', type_='unique')
    op.drop_column('users', 'username')
    op.drop_column('pending_users', 'username')
