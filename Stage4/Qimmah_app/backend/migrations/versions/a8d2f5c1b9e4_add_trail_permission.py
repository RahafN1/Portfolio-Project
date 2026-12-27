"""add canAddTrails to users and createdBy to trails

Revision ID: a8d2f5c1b9e4
Revises: f3b6c9e4a2d8
"""
import sqlalchemy as sa
from alembic import op

revision = 'a8d2f5c1b9e4'
down_revision = 'f3b6c9e4a2d8'
branch_labels = None
depends_on = None


def upgrade():
    op.add_column('users', sa.Column('canAddTrails', sa.Boolean(), nullable=False,
                                     server_default=sa.false()))
    with op.batch_alter_table('trails') as batch:
        batch.add_column(sa.Column('createdBy', sa.Integer(), nullable=True))
        batch.create_foreign_key('fk_trails_createdBy', 'users', ['createdBy'],
                                 ['id'], ondelete='SET NULL')


def downgrade():
    with op.batch_alter_table('trails') as batch:
        batch.drop_constraint('fk_trails_createdBy', type_='foreignkey')
        batch.drop_column('createdBy')
    op.drop_column('users', 'canAddTrails')
